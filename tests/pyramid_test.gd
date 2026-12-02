extends Node
## Amphion's Lyre: its rules (PyramidRules) for every size, sign and shape over many towers (the sums or
## differences, the numbers in range, the kinds of tower, the stones given, every stone found one at a time
## and one at least the other way round, a stone not ready yet, wrong numbers and the hint, the stars), the
## lyre's note, then the screen: the choices, an upside-down taking-away tower drawn upside down, a stone
## not ready yet, choosing a stone, wrong numbers, the right one flying in, a whole tower and its tune,
## the next tower, the end with its stars, and back to the choices.
##   godot --headless --path . res://tests/pyramid_test.tscn
## Exits with 0 on success, 1 on failure.

var _failures := 0


func _ready() -> void:
	var stand_in := Node.new()  # this node stays while the screens change
	get_tree().root.add_child.call_deferred(stand_in)
	await get_tree().process_frame
	get_tree().current_scene = stand_in
	App.language = "en"
	TranslationServer.set_locale("en")
	App.voice_on = false
	var scores := "user://test_progress.cfg"  # (the player's own best scores are left alone)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(scores))
	App.use_progress_file(scores)
	_test_rules()
	_test_note()
	await _test_screen()
	App.use_progress_file("user://progress.cfg")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(scores))
	print("FAILED: %d" % _failures if _failures > 0 else "ALL PASSED")
	get_tree().quit(1 if _failures > 0 else 0)


func _test_rules() -> void:
	print("rules")
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for size in PyramidRules.SIZES.size():
		var spec: Array = PyramidRules.SIZES[size]
		for sign in 3:
			for shape in 3:
				var biggest := {}
				for game in 8:
					var r := PyramidRules.new(size, sign, shape, rng)
					var what := "size %d, sign %d, shape %d" % [size + 1, sign, shape]
					_check(r.rows == spec[0] and r.size() == PyramidRules.count(spec[0]), "%s: %d rows" % [what, spec[0]])
					_check(r.key() == PyramidRules.key_of(size, sign, shape), "the key of the choice")
					var kinds := {}
					var mistaken := 0
					while not r.level_done():
						kinds[Vector2i(int(r.minus), int(r.inverted))] = true
						_check(r.minus == (sign == 1) or sign == 2, "%s: the sign" % what)
						_check(r.inverted == (shape == 1) or shape == 2, "%s: the shape" % what)
						_check_tower(r, what, spec)
						biggest[r.values.max()] = true
						mistaken += _solve_tower(r, rng)
						var before := r.towers_done
						r.next_tower()
						_check(r.towers_done == before + 1, "a tower counted")
					_check(r.towers_done == PyramidRules.TOWERS, "five towers")
					var signs := {}
					var shapes := {}
					for k: Vector2i in kinds:
						signs[k.x] = true
						shapes[k.y] = true
					_check(signs.size() == (2 if sign == 2 else 1), "%s: both signs when mixed (%s)" % [what, kinds.keys()])
					_check(shapes.size() == (2 if shape == 2 else 1), "%s: both shapes when mixed (%s)" % [what, kinds.keys()])
					var share := float(r.placed - mistaken) / r.placed
					var expected := 3 if share >= 0.8 else (2 if share >= 0.5 else 1)
					_check(r.first_try == r.placed - mistaken and r.stars() == expected, "the stars count the stones found first (%d)" % r.stars())
				_check(biggest.size() >= 3, "size %d, sign %d: different numbers (%s)" % [size + 1, sign, biggest.keys()])
	for size in 4:
		_check(PyramidRules.key_of(size, 0, 0) == size + 1, "adding, standing: the keys of the sizes as before")
	var r := PyramidRules.new(0)
	r.placed = 10
	for pair in [[8, 3], [5, 2], [4, 1]]:
		r.first_try = pair[0]
		_check(r.stars() == pair[1], "%d of 10 at the first try: %d stars" % pair)
	r.placed = 0
	_check(r.stars() == 1, "never none")


## Finds every stone of the tower one at a time, a wrong number (twice) first at every third stone of the
## first tower; how many stones had a wrong number.
func _solve_tower(r: PyramidRules, rng: RandomNumberGenerator) -> int:
	var mistaken := 0
	var k := 0
	while not r.tower_done():
		var ready: Array[Vector2i] = []
		for c in r.cells():
			if r.is_ready(c.x, c.y):
				ready.append(c)
		_check(not ready.is_empty(), "there is always a stone to find")
		if ready.is_empty():
			return mistaken
		for c in r.cells():  # a stone not ready yet: not a mistake
			if not r.is_known(c.x, c.y) and not r.is_ready(c.x, c.y):
				_check(r.answer(c.x, c.y, r.value(c.x, c.y)) == PyramidRules.Result.NOT_READY, "not ready yet")
				_check(r.mistakes[PyramidRules.index(c.x, c.y)] == 0 and not r.is_known(c.x, c.y), "and no mistake")
				break
		var c := ready[rng.randi_range(0, ready.size() - 1)]
		var why := r.reason(c.x, c.y)
		var v := r.value(c.x, c.y)
		if why["how"] == "made":
			_check(r.make(why["left"], why["right"]) == v, "found from the two it is made from")
		else:
			var made := r.make(v, why["other"]) if why["me_left"] else r.make(why["other"], v)
			_check(why["how"] == "back" and made == why["result"], "found from the one it helps make")
		if k % 3 == 0 and r.towers_done == 0:
			var wrong := v + 1 if v < r.high else v - 1
			_check(r.answer(c.x, c.y, wrong) == PyramidRules.Result.WRONG and not r.is_known(c.x, c.y), "a wrong number")
			_check(r.answer(c.x, c.y, wrong) == PyramidRules.Result.WRONG and r.hint_due(c.x, c.y), "twice: the hint")
			_check(r.tried[PyramidRules.index(c.x, c.y)] == [wrong], "the number tried, once")
			mistaken += 1
		_check(r.answer(c.x, c.y, v) == PyramidRules.Result.RIGHT and r.is_known(c.x, c.y), "the right number")
		k += 1
	return mistaken


func _check_tower(r: PyramidRules, what: String, spec: Array) -> void:
	var given := 0
	for c in r.cells():
		var v := r.value(c.x, c.y)
		_check(v >= 1 and v <= spec[1], "%s: numbers from 1 to %d (%d)" % [what, spec[1], v])
		if c.x + 1 < r.rows:
			_check(v == r.make(r.value(c.x + 1, c.y), r.value(c.x + 1, c.y + 1)), "%s: each stone made from the two next to it" % what)
		if r.is_given(c.x, c.y):
			given += 1
		_check(r.is_known(c.x, c.y) == r.is_given(c.x, c.y), "at the start only the given stones are known")
	_check(given == spec[2], "%s: %d stones given (%d)" % [what, spec[2], given])
	var biggest: int = r.values.max()
	_check(biggest * 10 >= spec[1] * 6, "%s: a big enough biggest number (%d)" % [what, biggest])
	var steps := r._solve(r.given)
	_check(steps["all"] and steps["back"] >= 1, "every stone can be found, one at least the other way round")
	var base_given := true
	for i in r.rows:
		base_given = base_given and r.is_given(r.rows - 1, i)
	_check(not base_given, "not just the wide row given")


func _test_note() -> void:
	print("note")
	var wav := Sound.string_note(440.0)
	var n := wav.data.size() / 2
	_check(wav.format == AudioStreamWAV.FORMAT_16_BITS and n == int(Sound.PLUCK_RATE * Sound.PLUCK_SECONDS), "a note of %d samples" % n)
	var loud := 0
	for k in range(0, 2000):
		loud = maxi(loud, absi(wav.data.decode_s16(k * 2)))
	var quiet := 0
	for k in range(n - 200, n):
		quiet = maxi(quiet, absi(wav.data.decode_s16(k * 2)))
	_check(loud > 4000 and quiet < 400, "it rings, then fades (%d, %d)" % [loud, quiet])
	# its pitch: the wave repeats itself best after one period (autocorrelation, from 0.2 s on)
	var start := int(Sound.PLUCK_RATE * 0.2)
	var best_lag := 0
	var best := -INF
	for lag in range(20, 120):
		var sum := 0.0
		for k in range(start, start + 2000):
			sum += float(wav.data.decode_s16(k * 2)) * float(wav.data.decode_s16((k + lag) * 2))
		if sum > best:
			best = sum
			best_lag = lag
	var hz := Sound.PLUCK_RATE / float(best_lag)
	_check(absf(hz - 440.0) <= 12.0, "its pitch is A (%.0f Hz)" % hz)


func _test_screen() -> void:
	print("screen")
	get_tree().change_scene_to_file("res://scenes/games/amphion_lyre.tscn")
	await _wait(0.4)
	var game := get_tree().current_scene
	_check(_has_text(game, "Amphion's Lyre") and _button(game, "Play") != null, "the choices")
	game.call("_choose_option", "size", 2)
	game.call("_choose_option", "sign", 1)
	game.call("_choose_option", "shape", 1)
	_button(game, "Play").pressed.emit()
	await _wait(0.5)
	var rules: PyramidRules = game.get("_rules")
	var tower: PyramidTower = game.get("_tower")
	_check(rules.size_index == 2 and rules.minus and rules.inverted, "tall towers, taking away, upside down")
	_check(tower.stone(0, 0).position.y > tower.stone(rules.rows - 1, 0).position.y, "drawn upside down: the wide row on top")
	_check(_bubble(game).begins_with("Each stone is the left stone above it minus the right one."), "and told how (%s)" % _bubble(game))
	var pad: Array = game.get("_pad")
	_check(tower.stones.size() == 10 and pad.size() == 20, "a tower of 10 stones, the numbers 1 to 20")
	for s: PyramidStone in tower.stones:
		_check(s.value == rules.value(s.r, s.i) and s.known == rules.is_known(s.r, s.i), "each stone shows its rules")
	var rect := Rect2(Vector2.ZERO, game.size)
	_check(rect.encloses(Rect2(tower.global_position, tower.size)), "the tower is on the screen")
	_check(Rect2(tower.global_position, tower.size).end.y <= (game.get("_pad_holder") as Control).position.y, "above the numbers")

	# a stone not ready yet
	var not_ready: PyramidStone = null
	for s: PyramidStone in tower.stones:
		if not s.known and not rules.is_ready(s.r, s.i):
			not_ready = s
	if not_ready != null:
		not_ready.pressed.emit()
		await _wait(0.1)
		_check(game.get("_selected") == null and _bubble(game).begins_with("Not this one yet"), "a stone not ready: told so")
		var glow_ok := true
		for s: PyramidStone in tower.stones:
			glow_ok = glow_ok and s.glowing == (not s.known and rules.is_ready(s.r, s.i))
		_check(glow_ok, "and the stones to start with glow")

	# a number before a stone
	(pad[0] as NumberTablet).pressed.emit()
	await _wait(0.05)
	_check(_bubble(game) == "First tap an empty stone.", "a number first: tap a stone (%s)" % _bubble(game))

	# a ready stone, two wrong numbers, then the right one
	var stone := _ready_stone(tower, rules)
	stone.pressed.emit()
	await _wait(0.1)
	_check(game.get("_selected") == stone and stone.selected, "the stone is chosen")
	_check(_bubble(game) == "Which number goes here?", "and asked (%s)" % _bubble(game))
	var v := stone.value
	var wrong1 := v % 20  # (the tablet of v + 1)
	var wrong2 := (v + 1) % 20
	(pad[wrong1] as NumberTablet).pressed.emit()
	await _wait(0.1)
	_check(not stone.known and (pad[wrong1] as NumberTablet).disabled, "a wrong number is put aside")
	_check(_bubble(game).find("We need") >= 0 or _bubble(game).find("from the left one") >= 0 or _bubble(game).find("too ") >= 0,
		"and Amphion says why (%s)" % _bubble(game))
	(pad[wrong2] as NumberTablet).pressed.emit()
	await _wait(0.1)
	_check((pad[v - 1] as NumberTablet).glowing, "after two the answer glows")
	(pad[v - 1] as NumberTablet).pressed.emit()
	await _wait(0.1)
	_check(game.get("_busy"), "the stone flies up")
	await _wait(_const(game, "FLY_TIME") + 0.2)
	_check(stone.known and not game.get("_busy") and _bubble(game).find(" − ") >= 0 and _bubble(game).find("= ") >= 0,
		"it lands, with its difference (%s)" % _bubble(game))
	_check(not (pad[wrong1] as NumberTablet).disabled, "the numbers are all back for the next stone")

	# the whole tower: its tune, then the next tower
	await _finish_tower(game, tower, rules, pad)
	_check(game.get("_busy"), "the tower plays its tune")
	await _wait(0.5 + 10 * _const(game, "NOTE_GAP") + _const(game, "NEXT_AFTER") + 0.5)
	_check(rules.towers_done == 1 and not game.get("_busy"), "one tower built")
	_check(_bubble(game) == "Now the next tower!", "the same kind again: just the next tower (%s)" % _bubble(game))
	_check(not rules.tower_done() and tower.stones.size() == 10, "the next tower comes")
	var known_ok := true
	for s: PyramidStone in tower.stones:
		known_ok = known_ok and s.known == rules.is_given(s.r, s.i)
	_check(known_ok, "with its own stones")

	# the end of a level
	rules.towers_done = PyramidRules.TOWERS - 1
	await _finish_tower(game, tower, rules, pad)
	await _wait(0.5 + 10 * _const(game, "NOTE_GAP") + _const(game, "NEXT_AFTER") + 0.5)
	_check(_has_text(game, "The walls of Thebes are finished!"), "five towers: the game is done")
	var key := PyramidRules.key_of(2, 1, 1)
	_check(App.best_score("amphion_lyre", key) == rules.stars(), "its stars are kept for its choice (%d)" % App.best_score("amphion_lyre", key))
	_check(App.best_score("amphion_lyre", 3) == 0, "not for another choice")
	_check(_button(game, "Play again") != null and _button(game, "Change game") != null, "and what next")
	_button(game, "Play again").pressed.emit()
	await _wait(0.3)
	var again: PyramidRules = game.get("_rules")
	_check(again != rules and again.key() == key and again.towers_done == 0, "play again: the same choice")
	game.call("on_back")
	await _wait(0.2)
	_check(_button(game, "Play") != null and (game.get("_best") as StarRow).filled == rules.stars(), "back: the choices, with the best stars")

	# a mixed game: the kind is told when it changes
	game.call("_choose_option", "sign", 2)
	game.call("_choose_option", "shape", 0)
	_button(game, "Play").pressed.emit()
	await _wait(0.3)
	var mixed: PyramidRules = game.get("_rules")
	var first_minus := mixed.minus
	await _finish_tower(game, game.get("_tower"), mixed, game.get("_pad"))
	await _wait(0.5 + 6 * _const(game, "NOTE_GAP") + _const(game, "NEXT_AFTER") + 0.5)
	_check(mixed.minus != first_minus, "+ and −: the next tower has the other sign")
	_check(_bubble(game).begins_with("Each stone is"), "and Amphion says how it is made (%s)" % _bubble(game))


func _ready_stone(tower: PyramidTower, rules: PyramidRules) -> PyramidStone:
	for s: PyramidStone in tower.stones:
		if not s.known and rules.is_ready(s.r, s.i):
			return s
	return null


## Taps the stones that can be found, and their numbers, until the tower is done.
func _finish_tower(game: Node, tower: PyramidTower, rules: PyramidRules, pad: Array) -> void:
	while not rules.tower_done():
		var s := _ready_stone(tower, rules)
		if s == null:
			_check(false, "a stone to find")
			return
		s.pressed.emit()
		(pad[s.value - 1] as NumberTablet).pressed.emit()
		await _wait(_const(game, "FLY_TIME") + 0.15)


func _const(game: Node, name: String) -> float:
	return (game.get_script() as GDScript).get_script_constant_map()[name]


func _bubble(game: Node) -> String:
	return (game.get("_bubble_label") as Label).text


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _button(root: Node, text: String) -> Button:
	for c in root.find_children("*", "Button", true, false):
		if (c as Button).text == text and (c as Button).is_visible_in_tree():
			return c
	return null


func _has_text(root: Node, text: String) -> bool:
	for c in root.find_children("*", "Label", true, false):
		if (c as Label).text == text and (c as Label).is_visible_in_tree():
			return true
	return false


func _check(ok: bool, what: String) -> void:
	if not ok:
		_failures += 1
		print("  FAIL: " + what)
