extends Control
## The Minotaur's Labyrinth — Arithmetic, the Agora of Numbers, Grade 1 (see docs/SPECIFICATION.md §5.2d).
## The labyrinth of Daedalus fills the screen. Theseus starts at its entrance on the left, where Ariadne
## holds the end of her red thread; the Minotaur, a gentle and lonely young bull, waits in the round
## chamber in the middle. One way only leads there; the other turnings are dead ends. Stone doors stand
## in some passages, on the way and on wrong turnings, and each opens with the missing number of its
## problem (3 + ? = 7): the child taps it among the number tablets. Tap a cell and Theseus walks there
## (up to the first door shut on the way); swipe, or an arrow key, and he walks that way to the next
## turning. The thread follows him and rolls back up when he goes back. A wrong number never shuts
## anything: Ariadne says why it is not right, the tablet is put aside, and after two at a door the
## right one glows. The rules are in LabyrinthRules, the labyrinth in LabyrinthBoard, the figures are
## StoryFigures.
## Pictures: assets/images/greek/minotaur_labyrinth/ (see assets/prompts/I_MINOTAUR_LABYRINTH.md);
## each has a drawn stand-in.

const ART := "greek/minotaur_labyrinth/"
const GAME_ID := "minotaur_labyrinth"  ## the key of its best stars (the level is the "seconds" of App.record_score)
const LEVEL_NAMES := ["Adding up to 10", "Adding and taking away up to 10", "Up to 20", "The great labyrinth, up to 20"]
const PRAISE := ["Great!", "Well done!", "Yes, that's it!", "Super!", "Brilliant!"]
const STRIP := 170.0  ## the room at the left for the back button and Ariadne
const MARGIN := 14.0
const STEP_TIME := 0.16  ## seconds for a step from one cell to the next
const HERO := 1.45  ## Theseus' picture, in cells
const MINOTAUR := 2.4
const HAND := Vector2(0.44, 0.51)  ## where Ariadne holds the ball of thread, in her picture (measure it again for a new picture)
const TILE := 88.0  ## a number tablet to choose (Ui.TOUCH_MIN)
const GAP_TILE := 100.0  ## a tablet of the problem
const OPEN_AFTER := 1.0  ## from the right number to the door opening
const END_AFTER := 2.6  ## from finding the Minotaur to the stars
const CONFETTI := [Color("e0a030"), Color("c8323c"), Color("3f7fc4"), Color("5aa05a"), Color("b060b0")]

var _rules: LabyrinthRules
var _board: LabyrinthBoard
var _bg: TextureRect
var _hero: StoryFigure
var _minotaur: StoryFigure
var _ariadne: StoryFigure
var _fx: Control  ## the sparkles, over everything
var _sparks: Array[Dictionary] = []
var _bubble: PanelContainer
var _bubble_label: Label
var _bubble_tween: Tween
var _question_holder: CenterContainer
var _question: PanelContainer
var _gap: NumberTablet  ## the "?" of the problem asked
var _note: Label  ## what Ariadne says while a problem is shown (in its panel, not over it)
var _pad: Array[NumberTablet] = []
var _menu: Control
var _playing := false
var _busy := false  ## a door opening, or the end
var _round := 0  ## counts the games, so what waits for one is dropped when the next begins
var _asking := -1  ## the door whose problem is shown
var _hero_cell := Vector2i.ZERO
var _queue: Array[Vector2i] = []  ## the cells still to walk
var _step_from := Vector2i.ZERO
var _step_to := Vector2i.ZERO
var _step_t := -1.0  ## 0 .. 1 along the step, -1 standing
var _ask_after := -1  ## the door to ask when the walk ends at it
var _target := Vector2i.ZERO  ## where the child sent him
var _dead_ends_said := {}
var _time := 0.0


func _ready() -> void:
	Ui.setup_screen(self)
	_add_background()
	_board = LabyrinthBoard.new()
	_board.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_board.flagstones = _bg.texture is GradientTexture2D
	_board.tapped.connect(_walk_to)
	_board.swiped.connect(_slide)
	add_child(_board)
	_minotaur = StoryFigure.new("minotaur", 200.0)
	add_child(_minotaur)
	_hero = StoryFigure.new("theseus", 100.0)
	add_child(_hero)
	_ariadne = StoryFigure.new("ariadne", 200.0)
	add_child(_ariadne)
	_build_question()
	_build_bubble()
	_fx = Control.new()
	_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx.draw.connect(_draw_fx)
	add_child(_fx)
	Ui.back_button(self)
	resized.connect(_layout)
	_choose_level()


## Back from a game goes to the choice of level (from there, out of the game).
func on_back() -> bool:
	if _playing:
		_choose_level()
		return true
	return false


## The floor of the courtyard under the whole screen (or warm sand).
func _add_background() -> void:
	_bg = TextureRect.new()
	_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	var picture := Ui.picture(ART + "floor.png")
	if picture != null:
		_bg.texture = picture
		_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	else:
		var grad := Gradient.new()
		grad.colors = PackedColorArray([Color("e8d6ac"), Color("d9c08c")])
		var tex := GradientTexture2D.new()
		tex.gradient = grad
		tex.fill_from = Vector2(0.5, 0.0)
		tex.fill_to = Vector2(0.5, 1.0)
		_bg.texture = tex
		_bg.stretch_mode = TextureRect.STRETCH_SCALE
	add_child(_bg)


## The problem of a door, over the half of the screen Theseus is not in: the problem on tablets, then
## every number to choose.
func _build_question() -> void:
	_question_holder = CenterContainer.new()
	_question_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_question_holder)
	_question = PanelContainer.new()
	_question_holder.add_child(_question)
	_question_holder.visible = false


func _build_bubble() -> void:
	var holder := CenterContainer.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	holder.offset_top = 16
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(holder)
	_bubble = PanelContainer.new()
	_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(_bubble)
	_bubble_label = Ui.label(_bubble, "", 28, Ui.INK, 640.0)
	_bubble.visible = false


# ---------- the levels ----------

## Before playing: the levels, each with its best stars. All are open.
func _choose_level() -> void:
	_playing = false
	_busy = false
	_round += 1
	_close_question()
	_hide_bubble()
	_set_play_ui(false)
	var col := _open_menu(tr("The Minotaur's Labyrinth"))
	Ui.label(col, tr("Choose a level"), 28, Ui.INK.lightened(0.15))
	var first: Button = null
	for i in LEVEL_NAMES.size():
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		col.add_child(row)
		var caption := "%d · %s" % [i + 1, tr(LEVEL_NAMES[i])]
		var b := Ui.button(row, caption, _start.bind(i), 28)
		b.custom_minimum_size = Vector2(620, 66)
		b.set_meta("sound", "start")
		row.add_child(StarRow.new(App.best_score(GAME_ID, i + 1)))
		if first == null:
			first = b
	first.call_deferred("grab_focus")


func _start(level: int) -> void:
	_round += 1
	_close_menu()
	_close_question()
	_rules = LabyrinthRules.new(level)
	_board.rules = _rules
	_playing = true
	_busy = false
	_queue = []
	_step_t = -1.0
	_ask_after = -1
	_dead_ends_said = {}
	_hero_cell = _rules.start
	_target = _rules.start
	_board.hero_cell = _hero_cell
	_board.asking = -1
	_hero.pose = "idle"
	_hero.facing_left = false
	_minotaur.pose = "wait"
	_ariadne.pose = "calm"
	_set_play_ui(true)
	_layout()
	_say(tr("Help Theseus find the Minotaur! Each door opens with the missing number."))


func _set_play_ui(on: bool) -> void:
	_board.visible = on
	_hero.visible = on
	_minotaur.visible = on
	_ariadne.visible = on


# ---------- the layout ----------

func _layout() -> void:
	if _rules == null:
		return
	var area := Rect2(STRIP, MARGIN, size.x - STRIP - MARGIN, size.y - 2.0 * MARGIN)
	var cell := floorf(minf(area.size.x / _rules.cols, area.size.y / _rules.rows))
	var maze_size := Vector2(_rules.cols, _rules.rows) * cell
	_board.cell = cell
	_board.maze = Rect2(area.position + (area.size - maze_size) / 2.0, maze_size)
	_hero.size = Vector2.ONE * cell * HERO
	_hero.pivot_offset = Vector2(_hero.size.x * StoryFigure.FEET, _hero.size.y)
	_minotaur.size = Vector2.ONE * cell * MINOTAUR
	_minotaur.pivot_offset = Vector2(_minotaur.size.x * StoryFigure.FEET, _minotaur.size.y)
	var side := minf(STRIP * 1.3, size.y * 0.42)
	_ariadne.size = Vector2(side, side)
	_ariadne.position = Vector2(_board.maze.position.x / 2.0 - side * StoryFigure.FEET, size.y - side - 6.0)
	_board.thread_from = _ariadne.position + _ariadne.size * HAND
	_place_figures()


## Theseus where he walks (a little below the middle of his cell, as if standing in it), the
## Minotaur in the middle of his chamber.
func _place_figures() -> void:
	var at := _board.center(_hero_cell)
	if _step_t >= 0.0:
		at = _board.center(_step_from).lerp(_board.center(_step_to), _step_t)
	_board.hero_at = at
	_hero.position = _hero.corner_for(at + Vector2(0.0, _board.cell * 0.32))
	_minotaur.position = _minotaur.corner_for(_board.center(_rules.minotaur) + Vector2(0.0, _board.cell * 0.45))


# ---------- walking ----------

## A tap: he walks to `target` by the one way there, up to the first door still shut (whose problem
## is then asked).
func _walk_to(target: Vector2i) -> void:
	if not _playing or _busy or not _rules.inside(target):
		return
	_close_question()
	_target = target
	var from := _step_to if _step_t >= 0.0 else _hero_cell
	var way := _rules.route(from, target)
	_queue = []
	_ask_after = -1
	for i in range(1, way.size()):
		var door := _rules.door_between(way[i - 1], way[i])
		if door >= 0 and not _rules.doors[door]["open"]:
			_ask_after = door
			break
		_queue.append(way[i])
	if _step_t < 0.0:
		_next_step()


## A swipe or an arrow: that way, and on along the corridor round its bends, up to the next turning, a
## dead end or the chamber.
func _slide(dir: int) -> void:
	if not _playing or _busy:
		return
	var c := _step_to if _step_t >= 0.0 else _hero_cell
	if not _rules.is_open(c, dir):
		return
	var d := dir
	for guard in _rules.cols * _rules.rows:
		c += LabyrinthRules.DIRS[d]
		var door := _rules.door_between(c - LabyrinthRules.DIRS[d], c)
		if _rules.in_room(c) or (door >= 0 and not _rules.doors[door]["open"]):
			break
		var ways: Array[int] = []
		for e in _rules.exits(c):
			if e != LabyrinthRules.OPPOSITE[d]:
				ways.append(e)
		if ways.size() != 1:
			break
		d = ways[0]
	_walk_to(c)


func _next_step() -> void:
	if _queue.is_empty():
		_step_t = -1.0
		_hero.pose = "idle"
		_hero.bounce = 0.0
		_place_figures()
		if _ask_after >= 0:
			var door := _ask_after
			_ask_after = -1
			_ask(door)
		return
	_step_from = _hero_cell
	_step_to = _queue.pop_front()
	_step_t = 0.0
	_hero.pose = "walk"
	if _step_to.x != _step_from.x:
		_hero.facing_left = _step_to.x < _step_from.x


func _arrived() -> void:
	_hero_cell = _step_to
	_step_t = -1.0
	_rules.visit(_hero_cell)
	_board.hero_cell = _hero_cell
	_place_figures()
	if _rules.reached:
		_found_minotaur()
		return
	if _queue.is_empty() and _ask_after < 0 and _rules.is_dead_end(_hero_cell) and not _dead_ends_said.has(_hero_cell):
		_dead_ends_said[_hero_cell] = true
		_ariadne.pose = "think"
		_say(tr("A dead end! Follow the thread back."))
	_next_step()


func _process(delta: float) -> void:
	_time += delta
	if _playing and _step_t >= 0.0:
		_step_t += delta / STEP_TIME
		_hero.bounce = sin(minf(_step_t, 1.0) * PI) * 0.6
		if _step_t >= 1.0:
			_arrived()
		else:
			_place_figures()
		_hero.queue_redraw()
	if _minotaur.visible:
		var joy := _minotaur.pose == "happy"
		_minotaur.bounce = absf(sin(_time * 6.0)) if joy else 0.0
		_minotaur.scale = Vector2.ONE if joy else Vector2(1.0, 1.0 + 0.02 * sin(_time * 2.0))
		_minotaur.queue_redraw()
		if _hero.pose == "happy" and _step_t < 0.0:
			_hero.bounce = absf(sin(_time * 6.0 + 1.0))
			_hero.queue_redraw()
	if not _sparks.is_empty():
		for s in _sparks:
			s["t"] += delta
			s["v"] += Vector2(0.0, 600.0) * delta
			s["p"] += s["v"] * delta
		_sparks = _sparks.filter(func(s: Dictionary) -> bool: return s["t"] < s["life"])
		_fx.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not _playing or _busy or _asking >= 0:
		return
	for pair in [["ui_left", LabyrinthRules.W], ["ui_right", LabyrinthRules.E], ["ui_up", LabyrinthRules.N],
			["ui_down", LabyrinthRules.S]]:
		if event.is_action_pressed(pair[0], true):
			get_viewport().set_input_as_handled()
			_slide(pair[1])
			return


# ---------- a door ----------

## He stands at a shut door: its problem, over the half of the screen he is not in.
func _ask(door: int) -> void:
	_asking = door
	_board.asking = door
	var d: Dictionary = _rules.doors[door]
	var other: Vector2i = d["b"] if d["a"] == _hero_cell else d["a"]
	if other.x != _hero_cell.x:
		_hero.facing_left = other.x < _hero_cell.x
	_ariadne.pose = "calm"
	var p: Dictionary = d["problem"]
	_show_question(door)
	Sound.play("whoosh")
	_say(tr("Which number is missing?"), "%s %s?" % [tr("Which number is missing?"), _spoken(p)])


func _show_question(door: int) -> void:
	for c in _question.get_children():
		c.queue_free()
	_pad = []
	var d: Dictionary = _rules.doors[door]
	var p: Dictionary = d["problem"]
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	_question.add_child(col)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	col.add_child(row)
	var numbers := [p["a"], p["b"], p["c"]]
	var signs := ["+" if p["plus"] else "−", "="]
	for k in 3:
		var t := NumberTablet.new(-1 if k == p["missing"] else numbers[k], GAP_TILE)
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t.focus_mode = Control.FOCUS_NONE
		row.add_child(t)
		if k == p["missing"]:
			_gap = t
			t.glowing = true
		if k < 2:
			var sign := Ui.label(row, signs[k], 60)
			sign.custom_minimum_size.x = 44.0
	_note = Ui.label(col, "", 28, Ui.INK, 700.0)
	var grid := GridContainer.new()
	grid.columns = 11
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	col.add_child(grid)
	var tried: Array = d["tried"]
	for n in _rules.choices():
		var t := NumberTablet.new(n, TILE)
		t.pressed.connect(_choose.bind(t))
		grid.add_child(t)
		_pad.append(t)
		if tried.has(n):
			_set_aside(t)
	if _rules.hint_due(door):
		_glow_answer()
	_place_question()
	_question_holder.visible = true
	for t in _pad:
		if not t.disabled:
			t.call_deferred("grab_focus")
			break


## Over the half of the screen he is not in, between the strip at the left and the right edge.
func _place_question() -> void:
	var top := _board.hero_at.y > size.y / 2.0
	_question_holder.anchor_left = 0.0
	_question_holder.anchor_right = 1.0
	_question_holder.offset_left = STRIP
	_question_holder.offset_right = 0.0
	if top:
		_question_holder.anchor_top = 0.0
		_question_holder.anchor_bottom = 0.0
		_question_holder.offset_top = MARGIN
		_question_holder.offset_bottom = MARGIN
		_question_holder.grow_vertical = Control.GROW_DIRECTION_END
	else:
		_question_holder.anchor_top = 1.0
		_question_holder.anchor_bottom = 1.0
		_question_holder.offset_top = -MARGIN
		_question_holder.offset_bottom = -MARGIN
		_question_holder.grow_vertical = Control.GROW_DIRECTION_BEGIN


func _close_question() -> void:
	_asking = -1
	if _board != null:
		_board.asking = -1
	_question_holder.visible = false
	for c in _question.get_children():
		c.queue_free()
	_pad = []
	_gap = null
	_note = null


func _set_aside(t: NumberTablet) -> void:
	t.disabled = true
	t.focus_mode = Control.FOCUS_NONE
	t.modulate.a = 0.35


func _glow_answer() -> void:
	var right := LabyrinthRules.answer_of(_rules.doors[_asking]["problem"])
	for t in _pad:
		t.glowing = t.value == right


func _choose(tablet: NumberTablet) -> void:
	if not _playing or _busy or _asking < 0 or tablet.disabled:
		return
	var door := _asking
	var p: Dictionary = _rules.doors[door]["problem"]
	var n := tablet.value
	if _rules.answer(door, n):
		_right(door, n)
		return
	Sound.play("oops")
	tablet.wobble()
	_set_aside(tablet)
	_ariadne.pose = "think"
	_say(_why_not(p, n))
	if _rules.hint_due(door):
		_glow_answer()
	for t in _pad:
		if not t.disabled:
			t.grab_focus()
			break


## Why `n` is not the missing number: what it makes ("3 + 5 = 8. We need 7."), or that it is too big or
## too small (for a missing result, or where it would take away more than there is).
func _why_not(p: Dictionary, n: int) -> String:
	var made := LabyrinthRules.made_with(p, n)
	if p["missing"] == 2 or made < 0:
		if LabyrinthRules.too_big_or_small(p, n) > 0:
			return tr("%d is too big. Try a smaller number.") % n
		return tr("%d is too small. Try a bigger number.") % n
	var a: int = n if p["missing"] == 0 else p["a"]
	var b: int = n if p["missing"] == 1 else p["b"]
	return "%d %s %d = %d. %s" % [a, "+" if p["plus"] else "−", b, made, tr("We need %d.") % p["c"]]


## The problem in words: "3 + how many = 7".
func _spoken(p: Dictionary) -> String:
	return LabyrinthRules.text(p).replace("?", tr("how many"))


## Right: the gap fills in, Ariadne is glad, and the door opens; then he goes on where he was sent.
func _right(door: int, n: int) -> void:
	_busy = true
	Sound.play("burst")
	_gap.value = n
	_gap.queue_redraw()
	for t in _pad:
		t.glowing = t.value == n
	_ariadne.pose = "happy"
	var p: Dictionary = _rules.doors[door]["problem"]
	_say("%s %s" % [tr(PRAISE[randi() % PRAISE.size()]), LabyrinthRules.text(p, n)])
	var round_now := _round
	get_tree().create_timer(OPEN_AFTER).timeout.connect(func() -> void:
		if round_now != _round:
			return
		_close_question()
		_board.open_door(door)
		Sound.play("coin")
		_burst(_board.door_center(door), 18)
		_busy = false
		_ariadne.pose = "calm"
		_go_through(door))


## Through the door just opened: on to where the child sent him if that is beyond it, else one step.
func _go_through(door: int) -> void:
	var d: Dictionary = _rules.doors[door]
	var beyond: Vector2i = d["b"] if d["a"] == _hero_cell else d["a"]
	var way := _rules.route(_hero_cell, _target)
	_walk_to(_target if way.has(beyond) else beyond)


# ---------- the Minotaur ----------

func _found_minotaur() -> void:
	_busy = true
	_queue = []
	_ask_after = -1
	_hero.pose = "happy"
	_hero.facing_left = _rules.minotaur.x < _hero_cell.x
	_minotaur.pose = "happy"
	_minotaur.facing_left = _hero_cell.x < _rules.minotaur.x
	_ariadne.pose = "happy"
	Sound.play("fanfare")
	_burst(_board.center(_rules.minotaur), 34)
	_say(tr("You found the Minotaur! Now he has a friend."))
	var round_now := _round
	get_tree().create_timer(END_AFTER).timeout.connect(func() -> void:
		if round_now == _round:
			_level_done())


func _level_done() -> void:
	_playing = false
	_busy = false
	_hide_bubble()
	var stars := _rules.stars()
	var new_best := App.record_score(GAME_ID, _rules.level + 1, stars)
	var col := _open_menu(tr("Theseus found the Minotaur!"))
	var row := CenterContainer.new()
	col.add_child(row)
	row.add_child(StarRow.new(stars, 64.0))
	if new_best:
		Ui.label(col, tr("New best!"), 36, Color("b8860b"))
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 16)
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(buttons)
	var focus := Ui.button(buttons, tr("Play again"), _start.bind(_rules.level), 28)
	focus.set_meta("sound", "start")
	if _rules.level + 1 < LEVEL_NAMES.size():
		focus = Ui.button(buttons, tr("Next level"), _start.bind(_rules.level + 1), 28)
		focus.set_meta("sound", "start")
	Ui.button(buttons, tr("Choose a level"), _choose_level, 28)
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


# ---------- sparkles ----------

func _burst(at: Vector2, count: int) -> void:
	for k in count:
		var a := randf_range(-PI * 0.92, -PI * 0.08)  # (upwards)
		_sparks.append({"p": at, "v": Vector2(cos(a), sin(a)) * randf_range(200.0, 480.0), "t": 0.0,
			"life": randf_range(0.9, 1.5), "color": CONFETTI[k % CONFETTI.size()], "size": randf_range(7.0, 13.0)})


func _draw_fx() -> void:
	for s in _sparks:
		var fade: float = 1.0 - s["t"] / s["life"]
		var c: Color = s["color"]
		c.a = fade
		var r: float = s["size"]
		var p: Vector2 = s["p"]
		var star := PackedVector2Array()
		for k in 10:
			var a: float = -PI / 2.0 + k * TAU / 10.0 + s["t"] * 4.0
			star.append(p + Vector2(cos(a), sin(a)) * (r if k % 2 == 0 else r * 0.45))
		_fx.draw_colored_polygon(star, c)


# ---------- what is said ----------

## Shown in the bubble (or, while a problem is shown, in its panel) and read aloud (`spoken`, if given,
## is read instead).
func _say(words: String, spoken: String = "") -> void:
	_hide_bubble()
	App.say(spoken if spoken != "" else words)
	if _note != null:
		_note.text = words
		return
	_bubble_label.text = words
	_bubble.visible = true
	_bubble.modulate.a = 1.0
	_bubble_tween = _bubble.create_tween()
	_bubble_tween.tween_interval(3.2)
	_bubble_tween.tween_property(_bubble, "modulate:a", 0.0, 0.4)
	_bubble_tween.tween_callback(func() -> void: _bubble.visible = false)


func _hide_bubble() -> void:
	if _bubble_tween != null and _bubble_tween.is_valid():
		_bubble_tween.kill()
	_bubble.visible = false
