class_name LabyrinthBoard
extends Control
## The labyrinth of The Minotaur's Labyrinth, seen from above, filling `maze` (cells of `cell` pixels):
## the floor's flagstones (when there is no floor picture), the Minotaur's round chamber, little marks
## on the cells Theseus has been to, Ariadne's red thread from her hand to him (the one way back to the
## entrance: it rolls back up when he goes back), the walls with their shadows, and the stone doors.
## A tap on a cell says which (`tapped`); a swipe says which way (`swiped`, a LabyrinthRules direction).
## Pictures (greek/minotaur_labyrinth/): wall.png (a seamless texture, repeated along the walls),
## chamber.png, door_closed.png, door_open.png; each has a drawn stand-in.

signal tapped(cell: Vector2i)
signal swiped(dir: int)

const ART := "greek/minotaur_labyrinth/"
const WALL := 0.26  ## the walls' thickness, as a part of a cell
const WALL_TILE := 2.6  ## the wall texture repeats every so many walls' thicknesses
const DOOR := 0.8  ## a door's side, as a part of a cell
const SWIPE := 40.0  ## pixels a press must move to be a swipe
const OPEN_TIME := 0.45
const THREAD := Color("c8323c")
const STONE := Color("9c6e44")
const STONE_TOP := Color("c4945e")
const FLAG := Color("ead9b0")

var rules: LabyrinthRules
var maze := Rect2()  ## where the cells are
var cell := 80.0
var flagstones := true  ## draw the floor's stones (no floor picture behind)
var thread_from := Vector2.ZERO  ## Ariadne's hand
var hero_cell := Vector2i.ZERO  ## the cell Theseus last stood on
var hero_at := Vector2.ZERO  ## where he is now (between two cells while he walks)
var asking := -1  ## the door being asked, which glows
var _opening := {}  ## door -> 0 .. 1, while it opens
var _time := 0.0
var _press := Vector2.ZERO
var _pressing := false
var _wall_tex: Texture2D
var _chamber_tex: Texture2D
var _door_closed: Texture2D
var _door_open: Texture2D


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED  # (the wall texture)
	_wall_tex = Ui.picture(ART + "wall.png")
	_chamber_tex = Ui.picture(ART + "chamber.png")
	_door_closed = Ui.picture(ART + "door_closed.png")
	_door_open = Ui.picture(ART + "door_open.png")


func center(c: Vector2i) -> Vector2:
	return maze.position + (Vector2(c) + Vector2(0.5, 0.5)) * cell


## The cell under `pos`, or (-1, -1) if it is not over the labyrinth.
func cell_at(pos: Vector2) -> Vector2i:
	if rules == null or not maze.grow(cell * 0.3).has_point(pos):
		return Vector2i(-1, -1)
	var c := Vector2i(((pos - maze.position) / cell).floor())
	return c.clamp(Vector2i.ZERO, Vector2i(rules.cols - 1, rules.rows - 1))


## The middle of the passage of door `i`.
func door_center(i: int) -> Vector2:
	var d: Dictionary = rules.doors[i]
	return (center(d["a"]) + center(d["b"])) / 2.0


func open_door(i: int) -> void:
	_opening[i] = 0.0


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			_press = mb.position
			_pressing = true
		elif _pressing:
			_pressing = false
			var moved := mb.position - _press
			if moved.length() >= SWIPE:
				if absf(moved.x) > absf(moved.y):
					swiped.emit(LabyrinthRules.E if moved.x > 0.0 else LabyrinthRules.W)
				else:
					swiped.emit(LabyrinthRules.S if moved.y > 0.0 else LabyrinthRules.N)
			else:
				var c := cell_at(mb.position)
				if c.x >= 0:
					tapped.emit(c)
		accept_event()


func _process(delta: float) -> void:
	_time += delta
	for i: int in _opening.keys():
		_opening[i] = minf(1.0, _opening[i] + delta / OPEN_TIME)
		if _opening[i] >= 1.0:
			_opening.erase(i)
	queue_redraw()


func _draw() -> void:
	if rules == null:
		return
	if flagstones:
		_draw_flagstones()
	_draw_chamber()
	_draw_visited()
	_draw_thread()
	_draw_walls()
	for i in rules.doors.size():
		_draw_door(i)


func _draw_flagstones() -> void:
	draw_rect(maze, FLAG)
	for y in rules.rows:
		for x in rules.cols:
			var shade := float((x * 7 + y * 13) % 5) / 5.0
			var r := Rect2(maze.position + Vector2(x, y) * cell, Vector2(cell, cell)).grow(-cell * 0.04)
			draw_rect(r, FLAG.darkened(0.03 + shade * 0.05))


## The chamber: a round mosaic floor (the picture, or rings of colour).
func _draw_chamber() -> void:
	var r := Rect2(maze.position + Vector2(rules.room.position) * cell, Vector2(rules.room.size) * cell)
	if _chamber_tex != null:
		draw_texture_rect(_chamber_tex, r.grow(-cell * WALL * 0.5), false)
		return
	var c := r.get_center()
	var radius := minf(r.size.x, r.size.y) * 0.46
	draw_circle(c, radius, Color("b8553a"))
	draw_circle(c, radius * 0.9, Color("f3e6c4"))
	draw_arc(c, radius * 0.75, 0.0, TAU, 64, Color("3f7fc4"), cell * 0.08, true)
	for k in 12:
		var a := TAU * k / 12.0
		draw_circle(c + Vector2(cos(a), sin(a)) * radius * 0.75, cell * 0.07, Color("e0a030"))
	draw_circle(c, radius * 0.4, Color("e9c46a"))


## A pair of small footprints on each cell he has been to, but is not on the thread now.
func _draw_visited() -> void:
	var on_thread := {}
	for c in rules.route(rules.start, hero_cell):
		on_thread[c] = true
	var mark := Color(0.45, 0.3, 0.18, 0.28)
	for c: Vector2i in rules.visited:
		if on_thread.has(c) or rules.in_room(c):
			continue
		var p := center(c)
		draw_circle(p + Vector2(-cell * 0.07, cell * 0.04), cell * 0.045, mark)
		draw_circle(p + Vector2(cell * 0.07, -cell * 0.04), cell * 0.045, mark)


## From Ariadne's hand, in at the entrance, along the one way to him.
func _draw_thread() -> void:
	var pts := PackedVector2Array([thread_from])
	var door := center(rules.start) - Vector2(cell * 0.75, 0.0)
	pts.append(Vector2(lerpf(thread_from.x, door.x, 0.6), door.y))
	pts.append(door)
	for c in rules.route(rules.start, hero_cell):
		pts.append(center(c))
	pts.append(hero_at)
	var w := maxf(3.0, cell * 0.055)
	draw_polyline(pts, Color(0.35, 0.05, 0.05, 0.35), w + 3.0, true)
	draw_polyline(pts, THREAD, w, true)


## Each wall is a strip along a grid line, as long as the cell plus the thickness (so the corners join),
## first all the shadows, then the stone.
func _draw_walls() -> void:
	var t := cell * WALL
	var strips: Array[Rect2] = []
	for y in rules.rows:
		for x in rules.cols:
			var c := Vector2i(x, y)
			var p := maze.position + Vector2(x, y) * cell
			if not rules.is_open(c, LabyrinthRules.N):
				strips.append(Rect2(p.x - t / 2.0, p.y - t / 2.0, cell + t, t))
			if not rules.is_open(c, LabyrinthRules.W) and c != rules.start:
				strips.append(Rect2(p.x - t / 2.0, p.y - t / 2.0, t, cell + t))
			if y == rules.rows - 1:
				strips.append(Rect2(p.x - t / 2.0, p.y + cell - t / 2.0, cell + t, t))
			if x == rules.cols - 1:
				strips.append(Rect2(p.x + cell - t / 2.0, p.y - t / 2.0, t, cell + t))
	var shadow := Vector2(t * 0.3, t * 0.45)
	for s in strips:
		draw_rect(Rect2(s.position + shadow, s.size), Color(0.2, 0.1, 0.02, 0.25))
	if _wall_tex != null:
		var k := (t * WALL_TILE) / float(_wall_tex.get_height())  # screen pixels per texture pixel
		for s in strips:
			draw_texture_rect_region(_wall_tex, s, Rect2(s.position / k, s.size / k))
	else:
		for s in strips:
			draw_rect(s, STONE)
		for s in strips:
			draw_rect(s.grow(-t * 0.18), STONE_TOP)


## A stone door standing in its passage: shut (with a "?" on its plaque), opening, or open.
func _draw_door(i: int) -> void:
	var d: Dictionary = rules.doors[i]
	var side := cell * DOOR
	var c := door_center(i)
	if i == asking:
		var pulse := 0.5 + 0.5 * sin(_time * 5.0)
		draw_circle(c, side * 0.62, Color(1.0, 0.97, 0.86, 0.35 + 0.2 * pulse))
		draw_arc(c, side * (0.6 + 0.04 * pulse), 0.0, TAU, 48, Color(1.0, 0.8, 0.2, 0.9), 4.0, true)
	var rect := Rect2(c - Vector2(side, side) / 2.0, Vector2(side, side))
	var shut := 0.0 if d["open"] else 1.0
	if _opening.has(i):
		shut = 1.0 - _opening[i]
	if shut < 1.0:
		_draw_door_open(rect, 1.0 - shut)
	if shut > 0.0:
		var r := Rect2(rect.get_center() - rect.size * shut / 2.0, rect.size * shut)
		_draw_door_closed(r, shut)


func _draw_door_closed(rect: Rect2, alpha: float) -> void:
	var tint := Color(1, 1, 1, alpha)
	if _door_closed != null:
		draw_texture_rect(_door_closed, rect, false, tint)
	else:
		var u := rect.size.x / 100.0
		var p := rect.position
		draw_rect(Rect2(p + Vector2(8, 6) * u, Vector2(84, 90) * u), Color("a8a39a", alpha))  # the stone frame
		draw_rect(Rect2(p + Vector2(18, 16) * u, Vector2(64, 80) * u), Color("8a5a30", alpha))  # the door
		for k in 3:
			draw_line(p + Vector2(18 + 16 * (k + 1), 18) * u, p + Vector2(18 + 16 * (k + 1), 94) * u,
				Color("6e4424", alpha), 2.0 * u)
	var plaque := rect.size.x * 0.4
	var at := rect.position + Vector2((rect.size.x - plaque) / 2.0, rect.size.y * 0.3)
	if alpha > 0.5:
		NumberTablet.draw_tablet(self, Rect2(at, Vector2(plaque, plaque)), -1)


func _draw_door_open(rect: Rect2, alpha: float) -> void:
	if _door_open != null:
		draw_texture_rect(_door_open, rect, false, Color(1, 1, 1, alpha))
		return
	# two low stone posts and a threshold, in the colours of the walls
	var u := rect.size.x / 100.0
	var p := rect.position
	draw_rect(Rect2(p + Vector2(12, 44) * u, Vector2(76, 12) * u), Color(STONE_TOP, alpha * 0.7))
	draw_circle(p + Vector2(12, 50) * u, 12 * u, Color(STONE, alpha))
	draw_circle(p + Vector2(88, 50) * u, 12 * u, Color(STONE, alpha))
	draw_circle(p + Vector2(12, 48) * u, 8 * u, Color(STONE_TOP, alpha))
	draw_circle(p + Vector2(88, 48) * u, 8 * u, Color(STONE_TOP, alpha))
