class_name PyramidStone
extends BaseButton
## A stone of a tower in Amphion's Lyre: a block of stone with its number, or, while its number is not
## found, a glowing outline of light with a "?" (Amphion's music holds its place). Tap an empty one to
## choose it. It can be chosen (`selected`, gold), glow (the hint: a stone that can be found now, or a
## stone's answer), wobble (not ready yet), and flash (just found, or ringing in the tower's tune).
## Picture: greek/amphion_lyre/stone.png (a block seen from the front, a little of its top showing); its
## number is written at NUMBER_AT. Without it a drawn block.

const PICTURE := "greek/amphion_lyre/stone.png"
const NUMBER_AT := Vector2(0.46, 0.53)  ## the middle of its front, as a part of its size
const PICTURE_FACE := Rect2(4, 12, 84, 82)  ## its front in the picture, in hundredths of its size
const DRAWN_FACE := Rect2(4, 18, 80, 80)  ## the front of the drawn block
const INK := Color("4a2a14")
const FRONT := Color("d8b27a")
const TOP := Color("ecd3a2")
const SIDE := Color("b98d58")
const LIGHT := Color(1.0, 0.93, 0.62)

var r := 0  ## its row, from the top
var i := 0  ## its place in the row, from the left
var value := 0
var known := false:
	set(v):
		known = v
		focus_mode = Control.FOCUS_NONE if v else Control.FOCUS_ALL
		mouse_default_cursor_shape = Control.CURSOR_ARROW if v else Control.CURSOR_POINTING_HAND
var selected := false
var glowing := false  ## the hint
var flash := 0.0  ## 1 .. 0: a golden flash fading
var _time := randf() * TAU
var _wobble := 0.0

static var _picture: Texture2D
static var _looked := false


func _init(p_r: int, p_i: int, p_value: int, p_known: bool, side: float) -> void:
	r = p_r
	i = p_i
	value = p_value
	known = p_known
	custom_minimum_size = Vector2(side, side)
	size = custom_minimum_size
	pivot_offset = size / 2.0
	add_to_group("silent")  # (the game plays its own sounds)
	if not _looked:
		_picture = Ui.picture(PICTURE)
		_looked = true


func wobble() -> void:
	_wobble = 0.5


func _process(delta: float) -> void:
	_time += delta
	_wobble = maxf(0.0, _wobble - delta)
	flash = maxf(0.0, flash - delta * 1.6)
	queue_redraw()


func _draw() -> void:
	var rect := Rect2(Vector2(sin(_wobble * 40.0) * 8.0 * _wobble, 0.0), size)
	if glowing or flash > 0.0:
		var pulse := 0.5 + 0.5 * sin(_time * 5.0)
		var a := maxf(flash, (0.45 + 0.25 * pulse) if glowing else 0.0)
		draw_circle(rect.get_center(), size.x * 0.68, Color(LIGHT, a * 0.7))
	if known:
		_draw_block(rect)
		_draw_number(rect, str(value))
	else:
		_draw_slot(rect)
	if has_focus() and not known:
		draw_arc(rect.get_center(), size.x * 0.62, 0.0, TAU, 40, Color.WHITE, 4.0, true)


func _draw_block(rect: Rect2) -> void:
	if _picture != null:
		draw_texture_rect(_picture, rect, false)
		return
	var u := rect.size.x / 100.0
	var p := rect.position
	draw_colored_polygon(PackedVector2Array([p + Vector2(4, 18) * u, p + Vector2(18, 4) * u,
		p + Vector2(98, 4) * u, p + Vector2(84, 18) * u]), TOP)
	draw_colored_polygon(PackedVector2Array([p + Vector2(84, 18) * u, p + Vector2(98, 4) * u,
		p + Vector2(98, 84) * u, p + Vector2(84, 98) * u]), SIDE)
	draw_rect(Rect2(p + Vector2(4, 18) * u, Vector2(80, 80) * u), FRONT)
	draw_rect(Rect2(p + Vector2(4, 18) * u, Vector2(80, 80) * u), SIDE.darkened(0.2), false, 2.0 * u)


## An empty place, where the stone's front will be: a glowing golden outline, brighter when chosen,
## with a "?".
func _draw_slot(rect: Rect2) -> void:
	var u := rect.size.x / 100.0
	var pulse := 0.5 + 0.5 * sin(_time * 3.0 + r + i)
	var f := PICTURE_FACE if _picture != null else DRAWN_FACE
	var face := Rect2(rect.position + f.position * u, f.size * u)
	var fill := Color(1.0, 0.86, 0.45, 0.3 + 0.12 * pulse)
	var line := Color(0.85, 0.55, 0.08, 0.75 + 0.25 * pulse)
	if selected:
		fill = Color(1.0, 0.8, 0.3, 0.8)
		line = Color(0.9, 0.45, 0.0)
	draw_rect(face, fill)
	draw_rect(face, line, false, (6.0 if selected else 4.0) * u)
	_draw_number(rect, "?", Color(INK, 0.7 if not selected else 1.0))


func _draw_number(rect: Rect2, text: String, color: Color = INK) -> void:
	var font := get_theme_default_font()
	var fs := int(rect.size.y * 0.44)
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var at := rect.position + rect.size * NUMBER_AT
	if _picture == null:
		at = rect.position + DRAWN_FACE.get_center() * (rect.size.x / 100.0)
	draw_string(font, at + Vector2(-w / 2.0, fs * 0.36), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)
