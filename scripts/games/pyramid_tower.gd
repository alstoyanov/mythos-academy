class_name PyramidTower
extends Control
## A tower of Amphion's Lyre: the PyramidStones of a PyramidRules tower in their rows, the result stone
## in the middle, each row one stone wider, every stone over (or, upside down, under) the gap between the
## two it is made from. As in the textbook, a "+" (or "−") between the stones of a row and a little arrow
## from each stone to the ones it helps make: up, or down when the tower is upside down. The tower stands
## on a parchment panel (as the number tablets do), so the painted background never hides its empty
## stones or its signs.
## `stone_pressed` when an empty stone is tapped.

signal stone_pressed(stone: PyramidStone)

const GAP := 0.36  ## between two stones of a row (for the "+"), as a part of a stone
const RISE := 0.26  ## between two rows (for the arrows), as a part of a stone
const PAD := 0.24  ## the panel's room around the stones, as a part of a stone
const INK := Color("4a2a14")  ## the signs
const ARROW := Color(0.29, 0.17, 0.08, 0.7)

var rules: PyramidRules
var side := 100.0
var stones: Array[PyramidStone] = []  ## by PyramidRules.index
var _panel: StyleBox


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel = Ui.theme().get_stylebox("panel", "PanelContainer")


## The size of a tower of `rows` rows of stones of `p_side`, with its panel.
static func size_for(rows: int, p_side: float) -> Vector2:
	return Vector2(rows * p_side + (rows - 1) * p_side * GAP, rows * p_side + (rows - 1) * p_side * RISE) 		+ Vector2.ONE * 2.0 * PAD * p_side


## The biggest stone for a tower of `rows` rows to fit in `room`.
static func side_for(rows: int, room: Vector2) -> float:
	var unit := size_for(rows, 1.0)
	return minf(room.x / unit.x, room.y / unit.y)


## Builds the stones of `p_rules`' tower, `p_side` big.
func build(p_rules: PyramidRules, p_side: float) -> void:
	rules = p_rules
	side = p_side
	for s in stones:
		s.queue_free()
	stones = []
	size = size_for(rules.rows, side)
	for c in rules.cells():
		var s := PyramidStone.new(c.x, c.y, rules.value(c.x, c.y), rules.is_known(c.x, c.y), side)
		s.position = corner(c.x, c.y)
		s.pressed.connect(func() -> void: stone_pressed.emit(s))
		add_child(s)
		stones.append(s)
	queue_redraw()


func stone(r: int, i: int) -> PyramidStone:
	return stones[PyramidRules.index(r, i)]


## The top left corner of stone (r, i): row 0 (the result stone) at the top, or at the bottom when the
## tower is upside down.
func corner(r: int, i: int) -> Vector2:
	var step := side * (1.0 + GAP)
	var middle := size.x / 2.0
	var line := rules.rows - 1 - r if rules.inverted else r
	return Vector2(middle - side / 2.0 + (i - r / 2.0) * step, side * PAD + line * side * (1.0 + RISE))


func _draw() -> void:
	if rules == null:
		return
	draw_style_box(_panel, Rect2(Vector2.ZERO, size))
	var font := get_theme_default_font()
	var fs := int(side * 0.42)
	var mark := "−" if rules.minus else "+"
	for c in rules.cells():
		var at := corner(c.x, c.y)
		if c.y < c.x:  # a "+" or "−" before the next stone in the row
			var mid := at + Vector2(side + side * GAP / 2.0, side * 0.53)
			var w := font.get_string_size(mark, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			draw_string(font, mid + Vector2(-w / 2.0, fs * 0.36), mark, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, INK)
		if c.x > 0:  # arrows to the stones it helps make (over it, or under it upside down)
			for result in [Vector2i(c.x - 1, c.y - 1), Vector2i(c.x - 1, c.y)]:
				if result.y < 0 or result.y > result.x:
					continue
				var to_right: bool = result.y == c.y  # (the stone over, or under, its right half)
				var near := 0.06 if not rules.inverted else 0.98  # (its edge facing the result)
				var far := 0.98 if not rules.inverted else 0.06
				var from := at + Vector2(side * (0.72 if to_right else 0.28), side * near)
				var to := corner(result.x, result.y) + Vector2(side * (0.3 if to_right else 0.7), side * far)
				_arrow(from, to)


func _arrow(from: Vector2, to: Vector2) -> void:
	var w := maxf(2.0, side * 0.03)
	draw_line(from, to, ARROW, w, true)
	var d := (to - from).normalized()
	var n := Vector2(-d.y, d.x)
	var head := side * 0.1
	draw_colored_polygon(PackedVector2Array([to, to - d * head + n * head * 0.55, to - d * head - n * head * 0.55]), ARROW)
