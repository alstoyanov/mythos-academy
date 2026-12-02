class_name PyramidRules
extends RefCounted
## The rules of Amphion's Lyre (Arithmetic, Grade 1), without the screen: number pyramids. A tower of
## `rows` rows of stones: one result stone, and one more stone in each row away from it, down to the
## `base` row. Every stone is made from the two next to it on the base side: added (4 + 5 = 9), or, in a
## taking-away tower (`minus`), the left one minus the right one (9 − 4 = 5). Rows count from the result
## stone (row 0) to the base (row rows - 1); stone (r, i) is made from (r + 1, i) and (r + 1, i + 1).
## A tower stands with its base at the bottom, or (`inverted`) upside down, its base at the top: that
## only changes how it is drawn.
## Some stones are given; the child finds the others, one at a time: a stone can be found ("ready") when
## the two it is made from are known, or the one it helps make and the other one beside it (then the
## other way round: 9 = 4 + ?, 5 = ? − 4, 5 = 9 − ?). In every tower one stone at least is found that
## other way; every number is at least 1 and at most the size's highest, and the biggest at least six
## tenths of it. A choice is a size, a sign (adding, taking away, or both mixed) and a shape (standing,
## upside down, or both mixed); a game is TOWERS towers.
## A wrong number only counts towards the hint (after HINT_AFTER at a stone its answer glows) and the
## stars, which count the stones placed at the first try (always at least one star). A stone that is not
## ready yet is not a mistake: the child is told to start elsewhere.

enum Result { RIGHT, WRONG, NOT_READY }
enum Sign { PLUS, MINUS, BOTH }
enum Shape { STANDING, UPSIDE_DOWN, BOTH }

const TOWERS := 5  ## towers in a game
const HINT_AFTER := 2
## By size (0 .. 3): [rows, highest number, stones given]
const SIZES := [
	[3, 10, 3],
	[3, 20, 3],
	[4, 20, 5],
	[4, 20, 4],
]

var size_index := 0
var sign: int = Sign.PLUS
var shape: int = Shape.STANDING
var rows := 3
var high := 10
var given_count := 3
var minus := false  ## this tower takes away
var inverted := false  ## this tower is upside down
var values: Array[int] = []  ## every stone's number, by index(r, i)
var known: Array[bool] = []  ## given, or found
var given: Array[bool] = []
var mistakes: Array[int] = []  ## wrong numbers at each stone
var tried: Array = []  ## the wrong numbers given at each stone
var towers_done := 0
var placed := 0  ## stones found
var first_try := 0  ## stones found at the first try
var _rng: RandomNumberGenerator
var _mix_minus := 0  ## (for the mixed choices: which towers take away, which are upside down)
var _mix_inverted := 0


func _init(p_size: int = 0, p_sign: int = Sign.PLUS, p_shape: int = Shape.STANDING,
		rng: RandomNumberGenerator = null) -> void:
	size_index = clampi(p_size, 0, SIZES.size() - 1)
	sign = p_sign
	shape = p_shape
	rows = SIZES[size_index][0]
	high = SIZES[size_index][1]
	given_count = SIZES[size_index][2]
	_rng = rng if rng != null else RandomNumberGenerator.new()
	if rng == null:
		_rng.randomize()
	_mix_minus = _rng.randi_range(0, 1)
	_mix_inverted = _rng.randi_range(0, 3)
	new_tower()


## The key of a choice's best stars (App.record_score): the sizes alone are 1 .. 4, as before signs
## and shapes could be chosen.
static func key_of(p_size: int, p_sign: int, p_shape: int) -> int:
	return 1 + p_size + 10 * p_sign + 100 * p_shape


func key() -> int:
	return key_of(size_index, sign, shape)


static func count(p_rows: int) -> int:
	return p_rows * (p_rows + 1) / 2


static func index(r: int, i: int) -> int:
	return r * (r + 1) / 2 + i


func size() -> int:
	return count(rows)


func value(r: int, i: int) -> int:
	return values[index(r, i)]


func is_known(r: int, i: int) -> bool:
	return known[index(r, i)]


func is_given(r: int, i: int) -> bool:
	return given[index(r, i)]


## Every stone as [r, i], from the result stone.
func cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for r in rows:
		for i in r + 1:
			out.append(Vector2i(r, i))
	return out


## What the two stones `left` and `right` make in this tower.
func make(left: int, right: int) -> int:
	return left - right if minus else left + right


# ---------- a new tower ----------

## Its kind (for the mixed choices: taking away every other tower, upside down every third), new
## numbers, and the stones given.
func new_tower() -> void:
	match sign:
		Sign.PLUS:
			minus = false
		Sign.MINUS:
			minus = true
		Sign.BOTH:
			minus = (towers_done + _mix_minus) % 2 == 1
	match shape:
		Shape.STANDING:
			inverted = false
		Shape.UPSIDE_DOWN:
			inverted = true
		Shape.BOTH:
			inverted = (towers_done + _mix_inverted) % 3 == 1
	var previous := values.duplicate()
	for attempt in 300:
		values = _taking_away() if minus else _adding()
		var biggest: int = values.max()
		if biggest <= high and biggest * 10 >= high * 6 and values != previous:
			break
	given = _choose_given()
	known = given.duplicate()
	mistakes = []
	tried = []
	for k in size():
		mistakes.append(0)
		tried.append([])


## Adding: the base row at random, the rest added up.
func _adding() -> Array[int]:
	var out: Array[int] = []
	out.resize(size())
	var most := maxi(1, high / (2 if rows == 3 else 5))
	for i in rows:
		out[index(rows - 1, i)] = _rng.randi_range(1, most + 1)
	for r in range(rows - 2, -1, -1):
		for i in r + 1:
			out[index(r, i)] = out[index(r + 1, i)] + out[index(r + 1, i + 1)]
	return out


## Taking away: from the result stone out to the base: in each next row the last stone is small and at
## random, and each stone before it is the one it makes plus the stone after it (so every left stone
## minus its right one makes the stone it holds, and none is below 1).
func _taking_away() -> Array[int]:
	var out: Array[int] = []
	out.resize(size())
	var most := maxi(2, high / (3 if rows == 3 else 6))
	out[0] = _rng.randi_range(1, most)
	for r in range(1, rows):
		out[index(r, r)] = _rng.randi_range(1, most + 1)
		for i in range(r - 1, -1, -1):
			out[index(r, i)] = out[index(r - 1, i)] + out[index(r, i + 1)]
	return out


## Of all the sets of `given_count` stones, those from which every stone can be found one at a time and
## at least one the other way round: one of them, at random.
func _choose_given() -> Array[bool]:
	var good: Array = []
	var n := size()
	for mask in 1 << n:
		if _bits(mask) != given_count:
			continue
		var g: Array[bool] = []
		for k in n:
			g.append((mask >> k) & 1 == 1)
		var steps := _solve(g)
		if steps["all"] and steps["back"] > 0:
			good.append(g)
	return good[_rng.randi_range(0, good.size() - 1)]


static func _bits(mask: int) -> int:
	var c := 0
	while mask > 0:
		c += mask & 1
		mask >>= 1
	return c


## Finds the stones one at a time from `start`: whether all can be found, and how many the other way round.
func _solve(start: Array[bool]) -> Dictionary:
	var k := start.duplicate()
	var back := 0
	var progress := true
	while progress:
		progress = false
		for c in cells():
			var how := _how(k, c.x, c.y)
			if how != "":
				k[index(c.x, c.y)] = true
				progress = true
				if how == "back":
					back += 1
	return {"all": not k.has(false), "back": back}


## How stone (r, i) can be found with the stones `k` known: "made" (from the two it is made from),
## "back" (from the one it helps make and the other one beside it), or "" (not yet; or known already).
func _how(k: Array, r: int, i: int) -> String:
	if k[index(r, i)]:
		return ""
	if r + 1 < rows and k[index(r + 1, i)] and k[index(r + 1, i + 1)]:
		return "made"
	for result in _results(r, i):
		var other := _other(r, i, result)
		if k[index(result.x, result.y)] and k[index(other.x, other.y)]:
			return "back"
	return ""


## The stones (r, i) helps make: up to two.
func _results(r: int, i: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if r == 0:
		return out
	if i - 1 >= 0:
		out.append(Vector2i(r - 1, i - 1))
	if i <= r - 1:
		out.append(Vector2i(r - 1, i))
	return out


## The other stone that makes `result` with (r, i).
func _other(r: int, i: int, result: Vector2i) -> Vector2i:
	return Vector2i(r, result.y + 1 if result.y == i else result.y)


# ---------- playing ----------

func is_ready(r: int, i: int) -> bool:
	return _how(known, r, i) != ""


## Why stone (r, i) can be found, for what is said: {"how": "made", "left", "right"} (the two it is made
## from), or {"how": "back", "result", "other", "me_left"} (the stone it helps make, the other stone
## beside it, and whether it is the left one of the two), or {"how": ""} when it is not ready.
func reason(r: int, i: int) -> Dictionary:
	var how := _how(known, r, i)
	if how == "made":
		return {"how": how, "left": value(r + 1, i), "right": value(r + 1, i + 1)}
	if how == "back":
		for result in _results(r, i):
			var o := _other(r, i, result)
			if is_known(result.x, result.y) and is_known(o.x, o.y):
				return {"how": how, "result": value(result.x, result.y), "other": value(o.x, o.y),
					"me_left": i < o.y}
	return {"how": ""}


## The child gives `number` for stone (r, i).
func answer(r: int, i: int, number: int) -> Result:
	var k := index(r, i)
	if known[k]:
		return Result.RIGHT
	if not is_ready(r, i):
		return Result.NOT_READY
	if number != values[k]:
		mistakes[k] += 1
		if not (tried[k] as Array).has(number):
			(tried[k] as Array).append(number)
		return Result.WRONG
	known[k] = true
	placed += 1
	if mistakes[k] == 0:
		first_try += 1
	return Result.RIGHT


func hint_due(r: int, i: int) -> bool:
	return mistakes[index(r, i)] >= HINT_AFTER


func tower_done() -> bool:
	return not known.has(false)


## The tower is finished: count it, and (unless the game is done) start the next.
func next_tower() -> void:
	towers_done += 1
	if not level_done():
		new_tower()


func level_done() -> bool:
	return towers_done >= TOWERS


## The numbers to choose from: 1 up to the highest.
func choices() -> Array[int]:
	var out: Array[int] = []
	for n in range(1, high + 1):
		out.append(n)
	return out


## 3 stars for 8 stones in 10 at the first try, 2 for half of them, else 1.
func stars() -> int:
	if placed == 0:
		return 1
	var share := float(first_try) / placed
	if share >= 0.8:
		return 3
	return 2 if share >= 0.5 else 1
