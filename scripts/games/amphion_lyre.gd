extends Control
## Amphion's Lyre — Arithmetic, the Agora of Numbers, Grade 1 (see docs/SPECIFICATION.md §5.2e).
## Number pyramids. Amphion builds the walls of Thebes with music: when he plays his lyre, the stones rise
## and set themselves in place. Every stone of a tower is made from the two it stands on: added, or in a
## taking-away tower the left one minus the right one (as in the textbook: a "+" or "−" between them,
## arrows to the stone they make). An upside-down tower has its wide row at the top and is made
## downwards. Before playing, a parent or teacher chooses the size, the sign (+, −, or both mixed) and the
## shape (standing, upside down, or both mixed). Some stones are there; the others are glowing outlines
## with a "?". The child taps one, then its number among the tablets along the bottom: the stone flies
## into its place and the lyre plays a note. A stone that cannot be found yet (too few numbers round it)
## only wobbles, and the stones that can be found glow. A wrong number shuts nothing: Amphion says why,
## the tablet is put aside for that stone, and after two its answer glows. A finished tower plays its
## tune, stone by stone from its wide row on; five towers finish the walls. No timer, nothing is taken
## away. The rules are in PyramidRules, the tower in PyramidTower (its
## stones PyramidStones), Amphion is a StoryFigure; the notes are Sound.pluck.
## Pictures: assets/images/greek/amphion_lyre/ (see assets/prompts/J_AMPHION_LYRE.md); each has a drawn
## stand-in.

const ART := "greek/amphion_lyre/"
const GAME_ID := "amphion_lyre"  ## the key of its best stars (PyramidRules.key_of is the "seconds" of App.record_score)
const SIZE_NAMES := ["Small", "Small", "Tall", "Tall"]
const SIZE_CAPTIONS := ["up to 10", "up to 20", "up to 20", "fewer numbers"]
const SIGN_NAMES := ["+ Adding", "− Taking away", "+ and −"]
const SHAPE_NAMES := ["Standing", "Upside down", "Both"]
## What each kind of tower is, by [taking away][upside down].
const RULE_WORDS := [
	["Each stone is the two stones under it added together.", "Each stone is the two stones above it added together."],
	["Each stone is the left stone under it minus the right one.", "Each stone is the left stone above it minus the right one."],
]
const PRAISE := ["Great!", "Well done!", "Yes, that's it!", "Super!", "Brilliant!"]
const TILE := 88.0  ## a number tablet (Ui.TOUCH_MIN; smaller only if ten do not fit beside Amphion)
const PAD_GAP := 6.0
const PAD_MARGIN := 12.0
const MARGIN := 18.0
const MAX_STONE := 118.0
const FLY_TIME := 0.45
const NOTE_GAP := 0.16  ## between the notes of a tower's tune
const NEXT_AFTER := 1.2  ## from the end of the tune to the next tower
const CONFETTI := [Color("e0a030"), Color("c8323c"), Color("3f7fc4"), Color("5aa05a"), Color("b060b0")]

var _rules: PyramidRules
var _bg: TextureRect
var _tower: PyramidTower
var _amphion: StoryFigure
var _pad_holder: CenterContainer
var _pad_grid: GridContainer
var _pad: Array[NumberTablet] = []
var _progress: Control  ## the towers of the level, along the top right
var _bubble_holder: Control
var _bubble: PanelContainer
var _bubble_label: Label
var _bubble_tween: Tween
var _fx: Control
var _sparks: Array[Dictionary] = []
var _menu: Control
var _selected: PyramidStone
var _tower_id := 0  ## counts the towers shown, so the stones are built again for a new one
var _built := Vector2(-1, 0)  ## [the tower id, the stone size] the stones were built for
var _size_choice := 0  ## (the choices stay while the game runs)
var _sign_choice := 0
var _shape_choice := 0
var _options := {}  ## a row of choices -> its buttons
var _best: StarRow
var _kind := Vector2i(-1, -1)  ## [taking away, upside down] of the tower shown (to tell when it changes)
var _playing := false
var _busy := false  ## a stone flying, or a tower's tune
var _round := 0  ## counts the games, so what waits for one is dropped when the next begins
var _time := 0.0


func _ready() -> void:
	Ui.setup_screen(self)
	_add_background()
	_amphion = StoryFigure.new("amphion", 360.0)
	add_child(_amphion)
	_tower = PyramidTower.new()
	_tower.stone_pressed.connect(_on_stone)
	add_child(_tower)
	_build_pad()
	_progress = Control.new()
	_progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_progress.draw.connect(_draw_progress)
	add_child(_progress)
	_build_bubble()
	_fx = Control.new()
	_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx.draw.connect(_draw_fx)
	add_child(_fx)
	Ui.back_button(self)
	resized.connect(_layout)
	_choose_options()


## Back from a game goes to the choices (from there, out of the game).
func on_back() -> bool:
	if _playing:
		_choose_options()
		return true
	return false


## Thebes being built on its hill (or a sky over green hills).
func _add_background() -> void:
	_bg = TextureRect.new()
	_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	var picture := Ui.picture(ART + "background.png")
	if picture != null:
		_bg.texture = picture
		_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	else:
		var grad := Gradient.new()
		grad.colors = PackedColorArray([Color("9fd0e6"), Color("e9f2ea"), Color("b7d39a"), Color("8fb873")])
		grad.offsets = PackedFloat32Array([0.0, 0.55, 0.62, 1.0])
		var tex := GradientTexture2D.new()
		tex.gradient = grad
		tex.fill_from = Vector2(0.5, 0.0)
		tex.fill_to = Vector2(0.5, 1.0)
		_bg.texture = tex
		_bg.stretch_mode = TextureRect.STRETCH_SCALE
	add_child(_bg)


func _build_pad() -> void:
	_pad_holder = CenterContainer.new()
	_pad_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_pad_holder)
	var panel := PanelContainer.new()
	var box := (Ui.theme().get_stylebox("panel", "PanelContainer") as StyleBoxFlat).duplicate() as StyleBoxFlat
	box.set_content_margin_all(PAD_MARGIN)
	panel.add_theme_stylebox_override("panel", box)
	_pad_holder.add_child(panel)
	_pad_grid = GridContainer.new()
	_pad_grid.columns = 10
	_pad_grid.add_theme_constant_override("h_separation", int(PAD_GAP))
	_pad_grid.add_theme_constant_override("v_separation", int(PAD_GAP))
	panel.add_child(_pad_grid)


## What Amphion says, above him.
func _build_bubble() -> void:
	_bubble_holder = CenterContainer.new()
	_bubble_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bubble_holder)
	_bubble = PanelContainer.new()
	_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bubble_holder.add_child(_bubble)
	_bubble_label = Ui.label(_bubble, "", 26, Ui.INK, 300.0)
	_bubble.visible = false


# ---------- the choices ----------

## Before playing: the size, the sign and the shape of the towers, the best stars of that choice, and Play.
func _choose_options() -> void:
	_playing = false
	_busy = false
	_round += 1
	_hide_bubble()
	_set_play_ui(false)
	var col := _open_menu(tr("Amphion's Lyre"))
	_option_row(col, tr("Tower"), "size", SIZE_NAMES, 190.0, SIZE_CAPTIONS)
	_option_row(col, tr("Sign"), "sign", SIGN_NAMES, 250.0)
	_option_row(col, tr("Shape"), "shape", SHAPE_NAMES, 250.0)
	var bottom := HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom.add_theme_constant_override("separation", 24)
	col.add_child(bottom)
	var best_label := Ui.label(bottom, tr("Best"), 28)
	best_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_best = StarRow.new(0, 44.0)
	_best.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bottom.add_child(_best)
	var play := Ui.button(bottom, tr("Play"), _start, 36)
	play.set_meta("sound", "start")
	for group in ["size", "sign", "shape"]:
		_mark(group)
	_update_best()
	play.call_deferred("grab_focus")


## A row of choices: its title, then a button for each (`captions`: a small line under each).
func _option_row(col: VBoxContainer, title: String, group: String, names: Array, width: float,
		captions: Array = []) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	col.add_child(row)
	var about := Ui.label(row, title, 28, Ui.INK, 130.0)
	about.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	about.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var buttons: Array[Button] = []
	for i in names.size():
		var holder := VBoxContainer.new()
		holder.add_theme_constant_override("separation", 0)
		row.add_child(holder)
		var b := Ui.button(holder, tr(names[i]), _choose_option.bind(group, i), 26)
		b.custom_minimum_size = Vector2(width, 68)
		b.set_meta("sound", "toggle")
		if i < captions.size():
			Ui.label(holder, tr(captions[i]), 22, Ui.INK.lightened(0.2))
		buttons.append(b)
	_options[group] = buttons


func _choose_option(group: String, i: int) -> void:
	match group:
		"size":
			_size_choice = i
		"sign":
			_sign_choice = i
		"shape":
			_shape_choice = i
	_mark(group)
	_update_best()


func _chosen(group: String) -> int:
	match group:
		"size":
			return _size_choice
		"sign":
			return _sign_choice
	return _shape_choice


func _mark(group: String) -> void:
	var buttons: Array = _options.get(group, [])
	for i in buttons.size():
		Ui.set_chosen(buttons[i], i == _chosen(group))


func _update_best() -> void:
	if _best != null:
		_best.filled = App.best_score(GAME_ID, PyramidRules.key_of(_size_choice, _sign_choice, _shape_choice))
		_best.queue_redraw()


func _start() -> void:
	_round += 1
	_close_menu()
	_rules = PyramidRules.new(_size_choice, _sign_choice, _shape_choice)
	_playing = true
	_busy = false
	_kind = Vector2i(-1, -1)
	for t in _pad:
		t.queue_free()
	_pad = []
	for n in _rules.choices():
		var t := NumberTablet.new(n, TILE)
		t.pressed.connect(_choose.bind(t))
		_pad_grid.add_child(t)
		_pad.append(t)
	_set_play_ui(true)
	_new_tower()


func _set_play_ui(on: bool) -> void:
	_tower.visible = on
	_amphion.visible = on
	_pad_holder.visible = on
	_progress.visible = on


## A new tower comes; Amphion says how its stones are made, at the start and whenever that changes.
func _new_tower() -> void:
	_selected = null
	_tower_id += 1
	_amphion.pose = "play"
	_layout()
	_tower.modulate.a = 0.0
	_tower.create_tween().tween_property(_tower, "modulate:a", 1.0, 0.35)
	_reset_pad()
	_progress.queue_redraw()
	var kind := Vector2i(int(_rules.minus), int(_rules.inverted))
	var rule := tr(RULE_WORDS[kind.x][kind.y])
	if _kind.x < 0:
		_say("%s %s" % [rule, tr("Tap an empty stone, then its number!")])
	elif kind != _kind:
		_say(rule)
	else:
		_say(tr("Now the next tower!"))
	_kind = kind


# ---------- the layout ----------

## Amphion in a column at the left, his words above him; the tower in the rest, over the number tablets.
func _layout() -> void:
	var left := clampf(size.x * 0.23, 290.0, 420.0)
	var side := minf(left, size.y * 0.56)
	_amphion.size = Vector2(side, side)
	_amphion.pivot_offset = Vector2(side * StoryFigure.FEET, side)
	_amphion.position = _amphion.corner_for(Vector2(left * 0.5, size.y - 8.0))
	_bubble_holder.position = Vector2(MARGIN, 120.0)
	_bubble_holder.size = Vector2(left - MARGIN, maxf(60.0, _amphion.position.y + side * 0.08 - 120.0))
	var tile := minf(TILE, floorf((size.x - left - MARGIN - 2.0 * PAD_MARGIN - 9.0 * PAD_GAP - 8.0) / 10.0))
	for t in _pad:
		t.custom_minimum_size = Vector2(tile, tile)
		t.size = t.custom_minimum_size
		t.pivot_offset = t.size / 2.0
	_pad_holder.position = Vector2(left, 0.0)
	_pad_holder.size = Vector2(size.x - left - MARGIN, 0.0)
	var pad_h := _pad_holder.get_combined_minimum_size().y
	_pad_holder.position.y = size.y - pad_h - MARGIN
	_pad_holder.size.y = pad_h
	_progress.position = Vector2(size.x - 5 * 44.0 - MARGIN, MARGIN)
	_progress.size = Vector2(5 * 44.0, 44.0)
	if _rules == null:
		return
	var room := Vector2(size.x - left - 2.0 * MARGIN, _pad_holder.position.y - MARGIN - 70.0)
	var stone := minf(MAX_STONE, PyramidTower.side_for(_rules.rows, room))
	if _built != Vector2(_tower_id, stone):  # (a new tower, or a new size: the stones keep what is found)
		_built = Vector2(_tower_id, stone)
		_tower.build(_rules, stone)
	var tower_size := PyramidTower.size_for(_rules.rows, stone)
	_tower.position = Vector2(left + (size.x - left - tower_size.x) / 2.0,
		60.0 + (room.y - tower_size.y) / 2.0)
	if _selected != null:
		_selected = _tower.stone(_selected.r, _selected.i)
		_selected.selected = true


# ---------- choosing ----------

func _on_stone(stone: PyramidStone) -> void:
	if not _playing or _busy or stone.known:
		return
	if not _rules.is_ready(stone.r, stone.i):
		Sound.play("oops")
		stone.wobble()
		_amphion.pose = "think"
		_deselect()
		_show_ready()
		_say(tr("Not this one yet. Start with a stone next to numbers you know!"))
		return
	_select(stone)


func _select(stone: PyramidStone) -> void:
	_deselect()
	_selected = stone
	stone.selected = true
	Sound.play("pop")
	_amphion.pose = "play"
	_reset_pad()
	var tried: Array = _rules.tried[PyramidRules.index(stone.r, stone.i)]
	for t in _pad:
		if tried.has(t.value):
			_set_aside(t)
	if _rules.hint_due(stone.r, stone.i):
		_glow_answer()
	_say(tr("Which number goes here?"))
	for t in _pad:
		if not t.disabled:
			t.call_deferred("grab_focus")
			break


func _deselect() -> void:
	for s in _tower.stones:
		s.selected = false
		s.glowing = false
	_selected = null


## After a stone not ready yet: the stones that can be found now glow.
func _show_ready() -> void:
	for s in _tower.stones:
		s.glowing = not s.known and _rules.is_ready(s.r, s.i)


func _reset_pad() -> void:
	for t in _pad:
		t.disabled = false
		t.focus_mode = Control.FOCUS_ALL
		t.modulate.a = 1.0
		t.glowing = false


func _set_aside(t: NumberTablet) -> void:
	t.disabled = true
	t.focus_mode = Control.FOCUS_NONE
	t.modulate.a = 0.35


func _glow_answer() -> void:
	var right := _rules.value(_selected.r, _selected.i)
	for t in _pad:
		t.glowing = t.value == right


func _choose(tablet: NumberTablet) -> void:
	if not _playing or _busy or tablet.disabled:
		return
	if _selected == null:
		_show_ready()
		_say(tr("First tap an empty stone."))
		return
	var stone := _selected
	var why := _rules.reason(stone.r, stone.i)
	var n := tablet.value
	match _rules.answer(stone.r, stone.i, n):
		PyramidRules.Result.RIGHT:
			_right(stone, tablet, why)
		PyramidRules.Result.WRONG:
			Sound.play("oops")
			tablet.wobble()
			_set_aside(tablet)
			_amphion.pose = "think"
			_say(_why_not(why, n))
			if _rules.hint_due(stone.r, stone.i):
				_glow_answer()
			for t in _pad:
				if not t.disabled:
					t.grab_focus()
					break


## Why `n` is not the stone's number. Made from two known stones: it is too big or too small, and how the
## stone is made ("8 is too small. Try a bigger number. Add the two stones under it."). Else what `n`
## makes with the other stone beside it ("3 + 5 = 8. We need 9."), or, taking away below 1, too big or
## too small.
func _why_not(why: Dictionary, n: int) -> String:
	var right := _rules.make(why["left"], why["right"]) if why["how"] == "made" else -1
	if why["how"] == "made":
		var how := "Take the right stone away from the left one."
		if not _rules.minus:
			how = "Add the two stones above it." if _rules.inverted else "Add the two stones under it."
		return "%s %s" % [_too(n, right), tr(how)]
	var o: int = why["other"]
	var left: int = n if why["me_left"] else o
	var right_stone: int = o if why["me_left"] else n
	var made := _rules.make(left, right_stone)
	if made < 1:  # (taking away more than there is: never a number below zero)
		return _too(n, n + 1 if why["me_left"] else n - 1)
	var sign := "−" if _rules.minus else "+"
	return "%d %s %d = %d. %s" % [left, sign, right_stone, made, tr("We need %d.") % why["result"]]


## "8 is too big. Try a smaller number." (or too small), for `n` against `right`.
func _too(n: int, right: int) -> String:
	if n > right:
		return tr("%d is too big. Try a smaller number.") % n
	return tr("%d is too small. Try a bigger number.") % n


## The sum (or difference) the stone just found is part of: "4 + 5 = 9", "9 − 4 = 5".
func _sum_text(stone: PyramidStone, why: Dictionary) -> String:
	var sign := "−" if _rules.minus else "+"
	if why["how"] == "made":
		return "%d %s %d = %d" % [why["left"], sign, why["right"], stone.value]
	var o: int = why["other"]
	if why["me_left"]:
		return "%d %s %d = %d" % [stone.value, sign, o, why["result"]]
	return "%d %s %d = %d" % [o, sign, stone.value, why["result"]]


## Right: a stone flies up from the tablet into its place, and the lyre plays its note.
func _right(stone: PyramidStone, tablet: NumberTablet, why: Dictionary) -> void:
	_busy = true
	_deselect()
	_reset_pad()
	_amphion.pose = "play"
	Sound.play("whoosh")
	var flying := PyramidStone.new(stone.r, stone.i, stone.value, true, _tower.side)
	flying.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flying.focus_mode = Control.FOCUS_NONE
	add_child(flying)
	move_child(flying, _fx.get_index())
	flying.global_position = tablet.global_position + (tablet.size - flying.size) / 2.0
	flying.scale = Vector2.ONE * (tablet.size.x / _tower.side)
	var round_now := _round
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(flying, "global_position", stone.global_position, FLY_TIME)
	tw.tween_property(flying, "scale", Vector2.ONE, FLY_TIME)
	tw.chain().tween_callback(func() -> void:
		flying.queue_free()
		if round_now != _round:
			return
		stone.known = true
		stone.flash = 1.0
		Sound.pluck(_note(stone))
		_burst(stone.global_position + stone.size / 2.0, 14)
		_amphion.pose = "happy"
		_say("%s %s" % [tr(PRAISE[randi() % PRAISE.size()]), _sum_text(stone, why)])
		_busy = false
		if _rules.tower_done():
			_tower_built())


## A stone's note: higher up the tower, and a little higher to the right in a row.
func _note(stone: PyramidStone) -> int:
	return (_rules.rows - 1 - stone.r) * 2 + stone.i


## The tower plays its tune, from the bottom row up; then it counts, and the next tower comes.
func _tower_built() -> void:
	_busy = true
	_amphion.pose = "play"
	var round_now := _round
	var tw := create_tween()
	tw.tween_interval(0.5)
	for r in range(_rules.rows - 1, -1, -1):
		for i in r + 1:
			var s := _tower.stone(r, i)
			tw.tween_callback(func() -> void:
				if round_now == _round:
					s.flash = 1.0
					Sound.pluck(_note(s)))
			tw.tween_interval(NOTE_GAP)
	tw.tween_callback(func() -> void:
		if round_now != _round:
			return
		Sound.play("coin")
		_amphion.pose = "happy"
		_burst(_tower.global_position + Vector2(_tower.size.x / 2.0, 0.0), 26)
		_say(tr("The tower is built!"))
		_rules.next_tower()
		_progress.queue_redraw())
	tw.tween_interval(NEXT_AFTER)
	tw.tween_callback(func() -> void:
		if round_now != _round:
			return
		_busy = false
		if _rules.level_done():
			_level_done()
		else:
			_new_tower())


# ---------- the end of a level ----------

func _level_done() -> void:
	_playing = false
	_busy = false
	_hide_bubble()
	_pad_holder.visible = false
	var stars := _rules.stars()
	var new_best := App.record_score(GAME_ID, _rules.key(), stars)
	Sound.play("fanfare")
	var col := _open_menu(tr("The walls of Thebes are finished!"))
	App.say(tr("The walls of Thebes are finished!"))
	var row := CenterContainer.new()
	col.add_child(row)
	row.add_child(StarRow.new(stars, 64.0))
	if new_best:
		Ui.label(col, tr("New best!"), 36, Color("b8860b"))
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 16)
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(buttons)
	var focus := Ui.button(buttons, tr("Play again"), _start, 28)
	focus.set_meta("sound", "start")
	Ui.button(buttons, tr("Change game"), _choose_options, 28)
	focus.call_deferred("grab_focus")


func _open_menu(title: String) -> VBoxContainer:
	_close_menu()
	_menu = CenterContainer.new()
	_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_menu)
	move_child(_menu, _fx.get_index())  # (under the sparkles and the back button)
	var panel := PanelContainer.new()
	_menu.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	panel.add_child(col)
	Ui.label(col, title, 44)
	return col


func _close_menu() -> void:
	if _menu != null:
		_menu.queue_free()
		_menu = null


# ---------- the towers of the level, sparkles ----------

## A little tower for each of the level's towers: gold when built.
func _draw_progress() -> void:
	if _rules == null:
		return
	for k in PyramidRules.TOWERS:
		var base := Vector2(k * 44.0 + 22.0, 40.0)
		var done := k < _rules.towers_done
		var fill := Color("e0a030") if done else Color(1, 1, 1, 0.55)
		var line := Color("8a5a20") if done else Color(0.35, 0.25, 0.15, 0.6)
		for r in 3:
			for i in 3 - r:
				var b := Rect2(base + Vector2((i - (2 - r) / 2.0) * 11.0 - 5.0, -(r + 1) * 11.0), Vector2(10, 10))
				_progress.draw_rect(b, fill)
				_progress.draw_rect(b, line, false, 1.5)


func _process(delta: float) -> void:
	_time += delta
	if _amphion.visible:
		var joy := _amphion.pose == "happy"
		_amphion.bounce = absf(sin(_time * 6.0)) * 0.5 if joy else 0.0
		_amphion.rotation = 0.03 * sin(_time * 2.4) if _amphion.pose == "play" else 0.0  # (swaying to his music)
		_amphion.queue_redraw()
	if not _sparks.is_empty():
		for s in _sparks:
			s["t"] += delta
			s["v"] += Vector2(0.0, 600.0) * delta
			s["p"] += s["v"] * delta
		_sparks = _sparks.filter(func(s: Dictionary) -> bool: return s["t"] < s["life"])
		_fx.queue_redraw()


func _burst(at: Vector2, count: int) -> void:
	for k in count:
		var a := randf_range(-PI * 0.92, -PI * 0.08)  # (upwards)
		_sparks.append({"p": at, "v": Vector2(cos(a), sin(a)) * randf_range(200.0, 480.0), "t": 0.0,
			"life": randf_range(0.9, 1.5), "color": CONFETTI[k % CONFETTI.size()], "size": randf_range(7.0, 13.0),
			"note": k % 3 == 0})


## Stars of confetti, and among them a few little notes.
func _draw_fx() -> void:
	for s in _sparks:
		var fade: float = 1.0 - s["t"] / s["life"]
		var c: Color = s["color"]
		c.a = fade
		var r: float = s["size"]
		var p: Vector2 = s["p"]
		if s["note"]:
			_fx.draw_circle(p, r * 0.55, c)
			_fx.draw_line(p + Vector2(r * 0.5, 0.0), p + Vector2(r * 0.5, -r * 1.8), c, 2.0, true)
			continue
		var star := PackedVector2Array()
		for k in 10:
			var a: float = -PI / 2.0 + k * TAU / 10.0 + s["t"] * 4.0
			star.append(p + Vector2(cos(a), sin(a)) * (r if k % 2 == 0 else r * 0.45))
		_fx.draw_colored_polygon(star, c)


# ---------- what is said ----------

func _say(words: String) -> void:
	_hide_bubble()
	_bubble_label.text = words
	_bubble.visible = true
	_bubble.modulate.a = 1.0
	App.say(words)
	_bubble_tween = _bubble.create_tween()
	_bubble_tween.tween_interval(3.6)
	_bubble_tween.tween_property(_bubble, "modulate:a", 0.0, 0.4)
	_bubble_tween.tween_callback(func() -> void: _bubble.visible = false)


func _hide_bubble() -> void:
	if _bubble_tween != null and _bubble_tween.is_valid():
		_bubble_tween.kill()
	_bubble.visible = false
