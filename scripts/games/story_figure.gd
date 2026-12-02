class_name StoryFigure
extends Control
## A character of a mini game, in one of its poses, standing on the bottom edge of its square, FEET across
## (the framing of tools/prepare_art.py "figure"); `facing_left` mirrors it there, `bounce` makes it hop.
## The Minotaur's Labyrinth: Theseus ("idle", "walk", "happy"), the Minotaur ("wait", "happy") and Ariadne
## ("calm", "happy", "think"), standing up out of the labyrinth seen from above like pieces on a board.
## Amphion's Lyre: Amphion ("play", "happy", "think").
## Pictures: <ART folder>/<who>_<pose>.png. A pose without its picture shows another picture of the
## same character (its first pose that has one), so painted and drawn figures are never mixed; with
## no picture at all, a drawn stand-in.

const ART := {
	"theseus": "greek/minotaur_labyrinth/",
	"minotaur": "greek/minotaur_labyrinth/",
	"ariadne": "greek/minotaur_labyrinth/",
	"amphion": "greek/amphion_lyre/",
}
const POSES := {
	"theseus": ["idle", "walk", "happy"],
	"minotaur": ["wait", "happy"],
	"ariadne": ["calm", "happy", "think"],
	"amphion": ["play", "happy", "think"],
}
const FEET := 0.45
const SKIN := Color("e8b48a")
const INK := Color("4a2e1c")

var who := "theseus"
var pose := "idle":
	set(v):
		pose = v
		queue_redraw()
var facing_left := false:
	set(v):
		facing_left = v
		queue_redraw()
var bounce := 0.0  ## 0 .. 1: a little hop (walking, joy)
var _pictures := {}


func _init(p_who: String, side: float) -> void:
	who = p_who
	pose = POSES[who][0]
	size = Vector2(side, side)
	pivot_offset = Vector2(side * FEET, side)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for p: String in POSES[who]:
		var tex := Ui.picture("%s%s_%s.png" % [ART[who], who, p])
		if tex != null:
			_pictures[p] = tex


## Where the top left corner goes for the feet to be at `feet`.
func corner_for(feet: Vector2) -> Vector2:
	return feet - Vector2(size.x * FEET, size.y)


func has_picture() -> bool:
	return _picture() != null


## The picture of the pose, or else another of the same character's (null: none at all).
func _picture() -> Texture2D:
	if _pictures.has(pose):
		return _pictures[pose]
	for p: String in POSES[who]:
		if _pictures.has(p):
			return _pictures[p]
	return null


func _draw() -> void:
	_draw_shadow()
	var lift := -size.y * 0.06 * bounce
	draw_set_transform(Vector2(2.0 * size.x * FEET if facing_left else 0.0, lift), 0.0, Vector2(-1.0 if facing_left else 1.0, 1.0))
	var picture := _picture()
	if picture != null:
		draw_texture_rect(picture, Rect2(Vector2.ZERO, size), false)
	else:
		match who:
			"theseus":
				_draw_theseus()
			"minotaur":
				_draw_minotaur()
			"amphion":
				_draw_amphion()
			_:
				_draw_ariadne()
	draw_set_transform(Vector2.ZERO)


## A soft oval shadow on the floor under the feet (it stays down when the figure hops).
func _draw_shadow() -> void:
	var c := Vector2(size.x * FEET, size.y * 0.985)
	var r := Vector2(size.x * 0.24, size.x * 0.07) * (1.0 - 0.25 * bounce)
	var pts := PackedVector2Array()
	for k in 24:
		var a := TAU * k / 24.0
		pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
	draw_colored_polygon(pts, Color(0.15, 0.08, 0.02, 0.22))


## Stand-ins: simple shapes in each one's colours, the arms telling the pose; `u` is a hundredth of the side.

func _draw_theseus() -> void:
	var u := size.x / 100.0
	var c := size.x * FEET
	var hip := Vector2(c, 76 * u)
	var neck := Vector2(c, 46 * u)
	var stride := 12.0 * u if pose == "walk" else 5.0 * u
	draw_line(hip, Vector2(c - stride, 99 * u), SKIN, 5 * u, true)
	draw_line(hip, Vector2(c + stride, 99 * u), SKIN, 5 * u, true)
	var hands := [neck + Vector2(-14, 18) * u, neck + Vector2(14, 18) * u]
	if pose == "happy":
		hands = [neck + Vector2(-14, -16) * u, neck + Vector2(14, -16) * u]
	elif pose == "walk":
		hands = [neck + Vector2(-16, 12) * u, neck + Vector2(17, 8) * u]
	draw_line(neck + Vector2(-7, 3) * u, hands[0], SKIN, 4.5 * u, true)
	draw_line(neck + Vector2(7, 3) * u, hands[1], SKIN, 4.5 * u, true)
	draw_colored_polygon(PackedVector2Array([
		neck + Vector2(-9, 0) * u, neck + Vector2(9, 0) * u, hip + Vector2(12, 6) * u, hip + Vector2(-12, 6) * u,
	]), Color("4f8fd0"))
	draw_line(hip + Vector2(-11, 0) * u, hip + Vector2(11, 0) * u, Color("e0b040"), 2.5 * u)
	_draw_head(neck + Vector2(0, -10) * u, 10 * u, Color("8a5a2b"), true)


func _draw_ariadne() -> void:
	var u := size.x / 100.0
	var c := size.x * FEET
	var neck := Vector2(c, 40 * u)
	draw_colored_polygon(PackedVector2Array([
		neck + Vector2(-9, 0) * u, neck + Vector2(9, 0) * u, Vector2(c + 22 * u, 99 * u), Vector2(c - 22 * u, 99 * u),
	]), Color("e8845c"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(c - 18 * u, 80 * u), Vector2(c + 18 * u, 80 * u), Vector2(c + 22 * u, 99 * u), Vector2(c - 22 * u, 99 * u),
	]), Color("f2c55c"))
	# the ball of thread always in the same hand at her waist (the thread starts there); the other waves
	# (happy) or is at her chin (thinking)
	var hands := [neck + Vector2(-12, 22) * u, neck + Vector2(8, 20) * u]
	if pose == "happy":
		hands[0] = neck + Vector2(-17, -14) * u
	elif pose == "think":
		hands[0] = neck + Vector2(-3, -4) * u
	draw_line(neck + Vector2(-7, 3) * u, hands[0], SKIN, 4 * u, true)
	draw_line(neck + Vector2(7, 3) * u, hands[1], SKIN, 4 * u, true)
	draw_circle(hands[1] + Vector2(0, 1) * u, 6 * u, Color("c8323c"))
	var head := neck + Vector2(0, -10) * u
	draw_colored_polygon(PackedVector2Array([
		head + Vector2(-12, -4) * u, head + Vector2(12, -4) * u, head + Vector2(13, 22) * u, head + Vector2(-13, 22) * u,
	]), Color("3a2418"))
	_draw_head(head, 10 * u, Color("3a2418"), pose != "think")


func _draw_minotaur() -> void:
	var u := size.x / 100.0
	var c := size.x * FEET
	var fur := Color("9a6a42")
	var cream := Color("f0dcb8")
	var happy := pose == "happy"
	var body := Vector2(c, 70 * u)
	draw_circle(body, 22 * u, fur)  # a round, soft body
	draw_circle(body + Vector2(0, 4) * u, 13 * u, cream)
	draw_line(body + Vector2(-10, 18) * u, Vector2(c - 11 * u, 99 * u), fur, 8 * u, true)
	draw_line(body + Vector2(10, 18) * u, Vector2(c + 11 * u, 99 * u), fur, 8 * u, true)
	var hands := [body + Vector2(-26, 8) * u, body + Vector2(26, 8) * u]
	if happy:
		hands = [body + Vector2(-30, -30) * u, body + Vector2(30, -30) * u]
	draw_line(body + Vector2(-16, -10) * u, hands[0], fur, 7 * u, true)
	draw_line(body + Vector2(16, -10) * u, hands[1], fur, 7 * u, true)
	var head := Vector2(c, 34 * u)
	draw_colored_polygon(PackedVector2Array([head + Vector2(-14, -6) * u, head + Vector2(-27, -16) * u,
		head + Vector2(-24, -6) * u]), cream)  # the little horns
	draw_colored_polygon(PackedVector2Array([head + Vector2(14, -6) * u, head + Vector2(27, -16) * u,
		head + Vector2(24, -6) * u]), cream)
	draw_circle(head + Vector2(-17, 0) * u, 5 * u, fur)  # ears
	draw_circle(head + Vector2(17, 0) * u, 5 * u, fur)
	draw_circle(head, 16 * u, fur)
	draw_circle(head + Vector2(0, 9) * u, 10 * u, Color("f2b8a8"))  # the muzzle
	draw_circle(head + Vector2(-4, 9) * u, 1.6 * u, INK)
	draw_circle(head + Vector2(4, 9) * u, 1.6 * u, INK)
	draw_circle(head + Vector2(-6, -3) * u, 2.6 * u, INK)
	draw_circle(head + Vector2(6, -3) * u, 2.6 * u, INK)
	if happy:
		draw_arc(head + Vector2(0, 12) * u, 4 * u, 0.2, PI - 0.2, 10, INK, 1.4 * u, true)
	else:
		draw_line(head + Vector2(-3, 15) * u, head + Vector2(3, 15) * u, INK, 1.4 * u, true)


## A young musician in a green chiton with a golden lyre; playing, the lyre held up and a hand on its
## strings.
func _draw_amphion() -> void:
	var u := size.x / 100.0
	var c := size.x * FEET
	var hip := Vector2(c, 74 * u)
	var neck := Vector2(c, 42 * u)
	draw_line(hip, Vector2(c - 6 * u, 99 * u), SKIN, 5 * u, true)
	draw_line(hip, Vector2(c + 6 * u, 99 * u), SKIN, 5 * u, true)
	draw_colored_polygon(PackedVector2Array([
		neck + Vector2(-10, 0) * u, neck + Vector2(10, 0) * u, hip + Vector2(14, 12) * u, hip + Vector2(-14, 12) * u,
	]), Color("4f9a6a"))
	draw_line(neck + Vector2(-10, 0) * u, hip + Vector2(8, 0) * u, Color("e8d9b0"), 3 * u, true)  # a sash
	var lyre := neck + Vector2(18, 14) * u  # the lyre, at his side
	var hands := [lyre + Vector2(-6, 4) * u, lyre + Vector2(2, 14) * u]
	match pose:
		"happy":
			lyre = neck + Vector2(16, -22) * u
			hands = [neck + Vector2(-16, -16) * u, lyre + Vector2(0, 14) * u]
		"think":
			hands = [neck + Vector2(2, -6) * u, lyre + Vector2(2, 14) * u]
	_draw_lyre(lyre, u)
	draw_line(neck + Vector2(-7, 3) * u, hands[0], SKIN, 4.5 * u, true)
	draw_line(neck + Vector2(7, 3) * u, hands[1], SKIN, 4.5 * u, true)
	var head := neck + Vector2(0, -10) * u
	_draw_head(head, 10 * u, Color("2e1c10"), pose != "think")
	draw_arc(head + Vector2(0, -3) * u, 11 * u, PI * 1.1, PI * 1.9, 12, Color("5aa05a"), 2.5 * u, true)  # a laurel


func _draw_lyre(at: Vector2, u: float) -> void:
	var gold := Color("d9a441")
	draw_arc(at + Vector2(0, 6) * u, 9 * u, 0.0, PI, 16, gold, 3 * u, true)  # the sound box
	draw_line(at + Vector2(-9, 6) * u, at + Vector2(-11, -14) * u, gold, 3 * u, true)  # the arms
	draw_line(at + Vector2(9, 6) * u, at + Vector2(11, -14) * u, gold, 3 * u, true)
	draw_line(at + Vector2(-12, -13) * u, at + Vector2(12, -13) * u, gold, 3 * u, true)  # the crossbar
	for k in 4:
		var x := -5.0 + k * 3.4
		draw_line(at + Vector2(x, -13) * u, at + Vector2(x, 12) * u, Color("fff4d6"), 1.0 * u, true)


func _draw_head(at: Vector2, r: float, hair: Color, smile: bool) -> void:
	draw_circle(at + Vector2(0, -r * 0.25), r * 1.15, hair)
	draw_circle(at, r, SKIN)
	draw_circle(at + Vector2(-r * 0.35, -r * 0.1), r * 0.12, INK)
	draw_circle(at + Vector2(r * 0.35, -r * 0.1), r * 0.12, INK)
	if smile:
		draw_arc(at + Vector2(0, r * 0.25), r * 0.38, 0.3, PI - 0.3, 10, INK, r * 0.1, true)
	else:
		draw_line(at + Vector2(-r * 0.25, r * 0.45), at + Vector2(r * 0.25, r * 0.45), INK, r * 0.1, true)
