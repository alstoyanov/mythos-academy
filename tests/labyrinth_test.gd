extends Node
## The Minotaur's Labyrinth: its rules (LabyrinthRules) on every level over many labyrinths (one way only
## to the chamber, wrong turnings, the doors, the problems, the answers, the stars), then the screen:
## walking to a door, wrong numbers and the hint, the right one opening the door, a dead end, a swipe,
## finding the Minotaur and the stars.
##   godot --headless --path . res://tests/labyrinth_test.tscn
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
	_test_maze()
	_test_problems()
	_test_answers()
	await _test_screen()
	App.use_progress_file("user://progress.cfg")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(scores))
	print("FAILED: %d" % _failures if _failures > 0 else "ALL PASSED")
	get_tree().quit(1 if _failures > 0 else 0)


func _test_maze() -> void:
	print("maze")
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for level in LabyrinthRules.LEVELS.size():
		var spec: Array = LabyrinthRules.LEVELS[level]
		var shortest := 1000
		var fewest_dead_ends := 1000
		for game in 60:
			var r := LabyrinthRules.new(level, rng)
			_check(r.cols == spec[0] and r.rows == spec[1], "level %d is %d x %d" % [level + 1, spec[0], spec[1]])
			_check(r.start.x == 0 and r.inside(r.start) and not r.in_room(r.start), "the entrance is on the left edge")
			_check(r.room.size == LabyrinthRules.ROOM and (Vector2(r.room.position) + Vector2(r.room.size) / 2.0).distance_to(Vector2(r.cols, r.rows) / 2.0) <= 0.75,
				"the chamber is in the middle")
			# a perfect maze outside the chamber: every cell reached, one passage fewer than cells
			var cells := 0
			var passages := 0
			var walls_ok := true
			for y in r.rows:
				for x in r.cols:
					var c := Vector2i(x, y)
					for d: int in LabyrinthRules.DIRS:
						var n: Vector2i = c + LabyrinthRules.DIRS[d]
						if r.is_open(c, d):
							walls_ok = walls_ok and r.inside(n) and r.is_open(n, LabyrinthRules.OPPOSITE[d])
							if not r.in_room(c) and not r.in_room(n) and (d == LabyrinthRules.E or d == LabyrinthRules.S):
								passages += 1
					if not r.in_room(c):
						cells += 1
						_check(not r.route(r.start, c).is_empty(), "every cell can be reached")
			_check(walls_ok, "walls are the same from both sides, and none open to the outside")
			_check(passages == cells - 1, "one way only between any two cells (%d passages, %d cells)" % [passages, cells])
			var doors_in := 0
			for y in range(r.room.position.y, r.room.end.y):
				for x in range(r.room.position.x, r.room.end.x):
					for n in r.neighbours(Vector2i(x, y)):
						if not r.in_room(n):
							doors_in += 1
			_check(doors_in == 1, "the chamber has one way in")
			_check(r.path[0] == r.start and r.in_room(r.path[-1]) and not r.in_room(r.path[-2]), "the way goes from the entrance into the chamber")
			_check(r.path == r.route(r.start, r.path[-1]), "the way is the route")
			shortest = mini(shortest, r.path.size())
			var dead_ends := 0
			for y in r.rows:
				for x in r.cols:
					if r.is_dead_end(Vector2i(x, y)):
						dead_ends += 1
			fewest_dead_ends = mini(fewest_dead_ends, dead_ends)
			# the doors
			var on_way := 0
			var on_side := 0
			var on_path := {}
			for i in r.path.size():
				on_path[r.path[i]] = i
			var passages_seen := {}
			for i in r.doors.size():
				var d: Dictionary = r.doors[i]
				var a: Vector2i = d["a"]
				var b: Vector2i = d["b"]
				_check(r.neighbours(a).has(b), "a door stands in a passage")
				_check(not d["open"] and not r.can_pass(a, b) and not r.can_pass(b, a), "a door starts shut")
				_check(r.door_between(b, a) == i, "the door is found either way round")
				var key := "%s-%s" % [a, b]
				_check(not passages_seen.has(key), "one door per passage")
				passages_seen[key] = true
				if d["on_path"]:
					on_way += 1
					_check(on_path.has(a) and on_path.has(b) and on_path[b] == on_path[a] + 1, "a door on the way, facing the entrance")
					_check(on_path[a] >= 1, "never in the first passage")
				else:
					on_side += 1
					_check(on_path.has(a) and not on_path.has(b) and not r.in_room(b), "a side door at a wrong turning")
			_check(on_way == spec[2], "level %d: %d doors on the way (%d)" % [level + 1, spec[2], on_way])
			_check(on_side == spec[3], "level %d: %d side doors (%d)" % [level + 1, spec[3], on_side])
			var last: Dictionary = r.doors[spec[2] - 1]
			_check(r.in_room(last["b"]), "the last door on the way is the chamber's")
		_check(shortest >= spec[0], "level %d: the way is long (at least %d cells, shortest %d)" % [level + 1, spec[0], shortest])
		_check(fewest_dead_ends >= 4, "level %d: wrong ways to take (at least %d dead ends)" % [level + 1, fewest_dead_ends])
		print("  level %d: shortest way %d cells, fewest dead ends %d" % [level + 1, shortest, fewest_dead_ends])


func _test_problems() -> void:
	print("problems")
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for level in LabyrinthRules.LEVELS.size():
		var high: int = LabyrinthRules.LEVELS[level][4]
		var takes: bool = LabyrinthRules.LEVELS[level][5]
		var kinds := {}
		for game in 60:
			var r := LabyrinthRules.new(level, rng)
			_check(r.choices().size() == high + 1 and r.choices()[0] == 0 and r.choices()[-1] == high, "the numbers 0 to %d to choose from" % high)
			var texts := {}
			for d in r.doors:
				var p: Dictionary = d["problem"]
				var a: int = p["a"]
				var b: int = p["b"]
				var c: int = p["c"]
				_check((a + b == c) if p["plus"] else (a - b == c), "a true equation (%s)" % LabyrinthRules.text(p, LabyrinthRules.answer_of(p)))
				_check(mini(a, mini(b, c)) >= 1 and maxi(a, maxi(b, c)) <= high, "numbers from 1 to %d (%s)" % [high, LabyrinthRules.text(p, LabyrinthRules.answer_of(p))])
				if high > 10:
					_check(b <= 9, "up to 20 a single digit is added or taken away")
				_check(takes or p["plus"], "level %d only adds" % (level + 1))
				_check(not texts.has(LabyrinthRules.text(p)), "no two doors alike")
				texts[LabyrinthRules.text(p)] = true
				kinds["%s%d" % [p["plus"], p["missing"]]] = true
				_check(LabyrinthRules.text(p).count("?") == 1, "one number missing")
		_check(kinds.size() == (6 if takes else 3), "level %d: every number can be the missing one (%s)" % [level + 1, kinds.keys()])
	var p := {"a": 3, "b": 4, "c": 7, "plus": true, "missing": 1}
	_check(LabyrinthRules.text(p) == "3 + ? = 7" and LabyrinthRules.text(p, 4) == "3 + 4 = 7", "the problem as shown")
	_check(LabyrinthRules.made_with(p, 5) == 8, "3 + 5 makes 8")
	var q := {"a": 9, "b": 4, "c": 5, "plus": false, "missing": 0}
	_check(LabyrinthRules.text(q) == "? − 4 = 5", "taking away, the first number missing")
	_check(LabyrinthRules.made_with(q, 2) == -1 and LabyrinthRules.too_big_or_small(q, 2) < 0, "2 − 4 is too small, not below zero")
	var t := {"a": 9, "b": 4, "c": 5, "plus": false, "missing": 1}
	_check(LabyrinthRules.made_with(t, 12) == -1 and LabyrinthRules.too_big_or_small(t, 12) > 0, "9 − 12 is too big")


func _test_answers() -> void:
	print("answers")
	var r := LabyrinthRules.new(1)
	var right := LabyrinthRules.answer_of(r.doors[0]["problem"])
	var wrong := (right + 1) % (r.high + 1)
	_check(not r.answer(0, wrong) and r.doors[0]["mistakes"] == 1 and not r.hint_due(0), "a wrong number is a mistake")
	_check(not r.doors[0]["open"] and r.opened == 0, "and opens nothing")
	_check(not r.answer(0, wrong) and r.doors[0]["tried"] == [wrong] and r.hint_due(0), "twice: the hint (the number tried once)")
	_check(r.answer(0, right) and r.doors[0]["open"] and r.can_pass(r.doors[0]["a"], r.doors[0]["b"]), "the right number opens the door")
	_check(r.opened == 1 and r.first_try == 0, "not at the first try")
	for i in range(1, r.doors.size()):
		_check(r.answer(i, LabyrinthRules.answer_of(r.doors[i]["problem"])), "door %d opens" % i)
	_check(r.opened == r.doors.size() and r.first_try == r.doors.size() - 1, "every door opened, all but one at the first try")
	r.opened = 10
	r.first_try = 8
	_check(r.stars() == 3, "8 of 10 at the first try: 3 stars")
	r.first_try = 5
	_check(r.stars() == 2, "5 of 10: 2 stars")
	r.first_try = 4
	_check(r.stars() == 1, "4 of 10: 1 star")
	r.opened = 0
	_check(r.stars() == 1, "never none")
	_check(not r.level_done(), "not done before he is in the chamber")
	r.visit(r.path[-1])
	_check(r.reached and r.level_done(), "done in the chamber")


func _test_screen() -> void:
	print("screen")
	get_tree().change_scene_to_file("res://scenes/games/minotaur_labyrinth.tscn")
	await _wait(0.4)
	var game := get_tree().current_scene
	_check(_has_text(game, "The Minotaur's Labyrinth"), "the choice of level")
	game.call("_start", 1)
	await _wait(0.3)
	var rules: LabyrinthRules = game.get("_rules")
	var board: LabyrinthBoard = game.get("_board")
	_check(board.maze.position.x >= _const(game, "STRIP") and board.maze.end.x <= game.size.x and board.maze.end.y <= game.size.y,
		"the labyrinth fills the screen beside Ariadne")
	_check(board.cell * rules.rows >= game.size.y - 2.0 * _const(game, "MARGIN") - rules.rows or
		board.cell * rules.cols >= game.size.x - _const(game, "STRIP") - _const(game, "MARGIN") - rules.cols, "as big as it can be")
	_check(game.get("_hero_cell") == rules.start, "Theseus at the entrance")

	# a dead end within reach: walking there, and Ariadne says so
	var dead_end := Vector2i(-1, -1)
	for y in rules.rows:
		for x in rules.cols:
			var c := Vector2i(x, y)
			if rules.is_dead_end(c) and _reachable(rules, rules.start, c) and dead_end.x < 0:
				dead_end = c
	if dead_end.x >= 0:
		board.tapped.emit(dead_end)
		await _wait_until(func() -> bool: return game.get("_hero_cell") == dead_end, 8.0)
		_check(game.get("_hero_cell") == dead_end, "he walks where tapped")
		_check(_bubble(game).begins_with("A dead end!"), "a dead end is told (%s)" % _bubble(game))
		_check(rules.visited.has(dead_end) and rules.visited.has(rules.start), "the cells walked are marked")

	# far beyond the first door: he stops at it, and its problem is asked
	var first: Dictionary = rules.doors[0]
	board.tapped.emit(rules.path[-1])
	await _wait_until(func() -> bool: return game.get("_asking") >= 0, 12.0)
	_check(game.get("_asking") == 0 and game.get("_hero_cell") == first["a"], "he stops at the first door, and it asks")
	var pad: Array = game.get("_pad")
	_check(pad.size() == rules.high + 1, "every number to choose (%d)" % pad.size())
	var p: Dictionary = first["problem"]
	var right := LabyrinthRules.answer_of(p)
	_check((game.get("_gap") as NumberTablet).value == -1, "the gap shows \"?\"")
	_check(_note(game) == "Which number is missing?", "the question (%s)" % _note(game))

	# two wrong numbers: told why, put aside, then the right one glows
	var wrong1 := (right + 1) % pad.size()
	var wrong2 := (right + 2) % pad.size()
	(pad[wrong1] as NumberTablet).pressed.emit()
	await _wait(0.1)
	_check(rules.doors[0]["mistakes"] == 1 and not rules.doors[0]["open"], "a wrong number opens nothing")
	_check(_note(game).find("We need") >= 0 or _note(game).find("too") >= 0, "and Ariadne says why (%s)" % _note(game))
	_check((pad[wrong1] as NumberTablet).disabled, "the wrong number is put aside")
	(pad[wrong2] as NumberTablet).pressed.emit()
	await _wait(0.1)
	_check((pad[right] as NumberTablet).glowing, "after two the right one glows")

	# going away and coming back: the same problem, the numbers tried still aside
	board.tapped.emit(rules.start)
	await _wait(0.1)
	_check(game.get("_asking") == -1 and not (game.get("_question_holder") as Control).visible, "walking away closes the problem")
	await _wait_until(func() -> bool: return game.get("_hero_cell") == rules.start, 12.0)
	board.tapped.emit(first["b"])
	await _wait_until(func() -> bool: return game.get("_asking") >= 0, 12.0)
	pad = game.get("_pad")
	_check(game.get("_asking") == 0 and (pad[wrong1] as NumberTablet).disabled and (pad[right] as NumberTablet).glowing,
		"back at the door: as it was left")

	# the right number: the door opens and he goes through
	(pad[right] as NumberTablet).pressed.emit()
	await _wait(0.1)
	_check(rules.doors[0]["open"] and (game.get("_gap") as NumberTablet).value == right, "the right number fills the gap")
	await _wait_until(func() -> bool: return game.get("_hero_cell") == first["b"], 4.0)
	_check(game.get("_hero_cell") == first["b"], "and he goes through the door")

	# a swipe: on along the corridor
	var here: Vector2i = game.get("_hero_cell")
	var exits := rules.exits(here)
	var go := -1
	for e in exits:
		var n: Vector2i = here + LabyrinthRules.DIRS[e]
		if rules.can_pass(here, n) and n != first["a"]:
			go = e
	if go >= 0:
		board.swiped.emit(go)
		await _wait_until(func() -> bool: return game.get("_step_t") < 0.0 and game.get("_hero_cell") != here or game.get("_asking") >= 0, 6.0)
		_check(game.get("_hero_cell") != here or game.get("_asking") >= 0, "a swipe sends him on")

	# every door on the way open: to the Minotaur, and the stars
	for i in rules.doors.size():
		if rules.doors[i]["on_path"] and not rules.doors[i]["open"]:
			rules.answer(i, LabyrinthRules.answer_of(rules.doors[i]["problem"]))
	game.call("_close_question")
	await _wait_until(func() -> bool: return game.get("_step_t") < 0.0, 3.0)
	board.tapped.emit(rules.minotaur)
	await _wait_until(func() -> bool: return rules.reached, 20.0)
	_check(rules.reached and (game.get("_minotaur") as StoryFigure).pose == "happy", "he finds the Minotaur, who is happy")
	_check(_bubble(game).begins_with("You found the Minotaur!"), "and is told so")
	await _wait(_const(game, "END_AFTER") + 0.3)
	_check(_has_text(game, "Theseus found the Minotaur!"), "the level is done")
	_check(App.best_score("minotaur_labyrinth", 2) == rules.stars(), "its stars are kept (%d)" % App.best_score("minotaur_labyrinth", 2))
	_check(_button(game, "Next level") != null and _button(game, "Choose a level") != null, "and what next")
	_button(game, "Next level").pressed.emit()
	await _wait(0.2)
	_check(game.get("_rules").level == 2 and game.get("_hero_cell") == game.get("_rules").start, "the next level starts")


## `to` can be walked to from `from` without a shut door.
func _reachable(r: LabyrinthRules, from: Vector2i, to: Vector2i) -> bool:
	var way := r.route(from, to)
	for i in range(1, way.size()):
		if not r.can_pass(way[i - 1], way[i]):
			return false
	return not way.is_empty()


func _const(game: Node, name: String) -> float:
	return (game.get_script() as GDScript).get_script_constant_map()[name]


func _wait_until(done: Callable, seconds: float) -> void:
	var left := seconds
	while left > 0.0 and not done.call():
		await _wait(0.05)
		left -= 0.05


func _note(game: Node) -> String:
	var note: Label = game.get("_note")
	return note.text if note != null else ""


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
