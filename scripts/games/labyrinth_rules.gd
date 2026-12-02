class_name LabyrinthRules
extends RefCounted
## The rules of The Minotaur's Labyrinth (Arithmetic, Grade 1), without the screen. A labyrinth of
## cols x rows cells: the entrance at the left edge (`start`), the Minotaur's chamber (ROOM cells) in
## the middle, with one door. It is a "perfect" maze: from any cell to any other there is exactly one
## way, so from the entrance one way only leads to the chamber (`path`) and every other turning is a
## dead end. Stone doors stand in some passages: the level's path doors on the way to the chamber (the
## last is the chamber's own door), and side doors at the mouths of wrong turnings, so a door does not
## give the way away. Each door has a problem with one number missing (3 + ? = 7, ? − 4 = 5, 6 + 2 = ?)
## and opens when the child gives it. A wrong number only counts towards the hint (after HINT_AFTER at
## a door its answer glows) and the stars, which count the doors opened at the first try (always at
## least one star). Nothing is ever taken away; no timer.

const N := 1
const E := 2
const S := 4
const W := 8
const DIRS := {N: Vector2i(0, -1), E: Vector2i(1, 0), S: Vector2i(0, 1), W: Vector2i(-1, 0)}
const OPPOSITE := {N: S, E: W, S: N, W: E}
const ROOM := Vector2i(3, 3)  ## the Minotaur's chamber, in cells
const HINT_AFTER := 2
const NEWEST := 0.55  ## how often the maze grows from its newest cell (long corridors) rather than any (more turnings)
const TRIES := 16  ## mazes made per level; the one with the longest way to the chamber is kept
const DEAD_ENDS := 8  ## at least a dead end for so many cells (and 4), so there are wrong ways to take
## By level (0 .. 3): [columns, rows, doors on the way, doors on wrong turnings, highest number, taking away too]
const LEVELS := [
	[9, 5, 3, 1, 10, false],
	[11, 6, 4, 2, 10, true],
	[12, 7, 5, 2, 20, true],
	[14, 8, 6, 2, 20, true],
]

var level := 0
var cols := 9
var rows := 5
var high := 10  ## no number above it
var take_away := false
var room := Rect2i()
var start := Vector2i.ZERO  ## the entrance: the left edge, the outside is to its west
var path: Array[Vector2i] = []  ## the way from `start` into the chamber (its last cell is inside)
var minotaur := Vector2i.ZERO  ## the middle of the chamber
## Each door: {"a", "b" (the cells on either side, "a" nearer the entrance), "on_path", "open",
## "problem" (see _problem), "mistakes", "tried" (the wrong numbers given)}.
var doors: Array[Dictionary] = []
var visited := {}  ## cells Theseus has stood on
var reached := false  ## he is in the chamber
var opened := 0  ## doors opened
var first_try := 0  ## doors opened at the first try
var _open := PackedInt32Array()  ## per cell: the directions with no wall
var _rng: RandomNumberGenerator


func _init(p_level: int = 0, rng: RandomNumberGenerator = null) -> void:
	level = clampi(p_level, 0, LEVELS.size() - 1)
	var spec: Array = LEVELS[level]
	cols = spec[0]
	rows = spec[1]
	high = spec[4]
	take_away = spec[5]
	_rng = rng if rng != null else RandomNumberGenerator.new()
	if rng == null:
		_rng.randomize()
	room = Rect2i((cols - ROOM.x) / 2, (rows - ROOM.y) / 2, ROOM.x, ROOM.y)
	minotaur = room.position + ROOM / 2
	_make_maze()
	_place_doors(spec[2], spec[3])
	visit(start)


# ---------- the maze ----------

func inside(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < cols and c.y < rows


func in_room(c: Vector2i) -> bool:
	return room.has_point(c)


## No wall between `c` and its neighbour in `dir` (a door may still be shut there).
func is_open(c: Vector2i, dir: int) -> bool:
	return inside(c) and (_open[c.y * cols + c.x] & dir) != 0


## The directions out of `c` with no wall.
func exits(c: Vector2i) -> Array[int]:
	var out: Array[int] = []
	for d: int in DIRS:
		if is_open(c, d):
			out.append(d)
	return out


func neighbours(c: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for d in exits(c):
		out.append(c + DIRS[d])
	return out


## The way from `from` to `to` through the passages (doors shut or not), both ends included.
func route(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var came := {from: from}
	var queue: Array[Vector2i] = [from]
	while not queue.is_empty():
		var c: Vector2i = queue.pop_front()
		if c == to:
			break
		for n in neighbours(c):
			if not came.has(n):
				came[n] = c
				queue.append(n)
	var out: Array[Vector2i] = []
	if not came.has(to):
		return out
	var c := to
	while c != from:
		out.push_front(c)
		c = came[c]
	out.push_front(from)
	return out


func _connect(a: Vector2i, b: Vector2i) -> void:
	for d: int in DIRS:
		if a + DIRS[d] == b:
			_open[a.y * cols + a.x] |= d
			_open[b.y * cols + b.x] |= OPPOSITE[d]


## Several mazes; of those with wrong ways enough (DEAD_ENDS, and turnings for the side doors), the
## one with the longest way to the chamber is kept.
func _make_maze() -> void:
	var best := PackedInt32Array()
	var best_start := Vector2i.ZERO
	var best_len := -1
	var side_doors: int = LEVELS[level][3]
	var dead_ends_needed := maxi(4, (cols * rows - ROOM.x * ROOM.y) / DEAD_ENDS)
	for attempt in TRIES:
		start = Vector2i(0, _rng.randi_range(0, rows - 1))
		_carve()
		path = route(start, _door_inside())
		var score := path.size()
		if _turnings().size() >= side_doors and dead_ends() >= dead_ends_needed:
			score += 1000
		if score > best_len:
			best_len = score
			best = _open.duplicate()
			best_start = start
	_open = best
	start = best_start
	path = route(start, _door_inside())


## A "growing tree" maze over the cells outside the chamber, then the chamber's own passages and its
## one door: on the side of it farthest from the entrance.
func _carve() -> void:
	_open = PackedInt32Array()
	_open.resize(cols * rows)
	var seen := {}
	for y in range(room.position.y, room.end.y):
		for x in range(room.position.x, room.end.x):
			seen[Vector2i(x, y)] = true
	var active: Array[Vector2i] = [start]
	seen[start] = true
	while not active.is_empty():
		var i := active.size() - 1 if _rng.randf() < NEWEST else _rng.randi_range(0, active.size() - 1)
		var c := active[i]
		var ways: Array[Vector2i] = []
		for d: int in DIRS:
			var n: Vector2i = c + DIRS[d]
			if inside(n) and not seen.has(n):
				ways.append(n)
		if ways.is_empty():
			active.remove_at(i)
			continue
		var next := ways[_rng.randi_range(0, ways.size() - 1)]
		_connect(c, next)
		seen[next] = true
		active.append(next)
	for y in range(room.position.y, room.end.y):
		for x in range(room.position.x, room.end.x):
			var c := Vector2i(x, y)
			if x + 1 < room.end.x:
				_connect(c, c + Vector2i(1, 0))
			if y + 1 < room.end.y:
				_connect(c, c + Vector2i(0, 1))
	var far := _distances(start)
	var door_out := Vector2i(-1, -1)
	var door_in := Vector2i(-1, -1)
	for y in range(room.position.y, room.end.y):
		for x in range(room.position.x, room.end.x):
			var c := Vector2i(x, y)
			if c == minotaur:
				continue
			for d: int in DIRS:
				var n: Vector2i = c + DIRS[d]
				if inside(n) and not in_room(n) and (door_out.x < 0 or far[n] > far[door_out]):
					door_out = n
					door_in = c
	_connect(door_out, door_in)


## How far each cell outside the chamber is from `from`, in steps.
func _distances(from: Vector2i) -> Dictionary:
	var far := {from: 0}
	var queue: Array[Vector2i] = [from]
	while not queue.is_empty():
		var c: Vector2i = queue.pop_front()
		for n in neighbours(c):
			if not far.has(n) and not in_room(n):
				far[n] = far[c] + 1
				queue.append(n)
	return far


## The chamber's cell behind its door.
func _door_inside() -> Vector2i:
	for y in range(room.position.y, room.end.y):
		for x in range(room.position.x, room.end.x):
			var c := Vector2i(x, y)
			for n in neighbours(c):
				if not in_room(n):
					return c
	return minotaur


## The wrong turnings off the way: [the cell on the way, the first cell of the turning], for turnings of
## at least two cells (a door there hides a real corridor).
func _turnings() -> Array:
	var on_path := {}
	for c in path:
		on_path[c] = true
	var out := []
	for i in range(1, path.size() - 1):
		var c := path[i]
		if in_room(c):
			continue
		for n in neighbours(c):
			if not on_path.has(n) and not in_room(n) and _branch_size(n, c) >= 2:
				out.append([c, n])
	return out


func _branch_size(first: Vector2i, from: Vector2i) -> int:
	var seen := {first: true, from: true}
	var queue: Array[Vector2i] = [first]
	var count := 0
	while not queue.is_empty():
		var c: Vector2i = queue.pop_front()
		count += 1
		for n in neighbours(c):
			if not seen.has(n):
				seen[n] = true
				queue.append(n)
	return count


## The doors on the way spread evenly along it (never in the first passage; the last is the chamber's
## door), then the side doors at turnings spread along it too.
func _place_doors(on_way: int, on_side: int) -> void:
	doors = []
	var used := {}
	var last := path.size() - 2  # the passage into the chamber
	for k in range(1, on_way):
		var i := clampi(int(round(float(k) * last / on_way)), 1, last - 1)
		while used.has(i) and i < last - 1:
			i += 1
		used[i] = true
		_add_door(path[i], path[i + 1], true)
	_add_door(path[last], path[last + 1], true)
	var turnings := _turnings()
	for i in range(turnings.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var t = turnings[i]
		turnings[i] = turnings[j]
		turnings[j] = t
	var chosen := []
	for t in turnings:  # (not two at the same cell, if there are turnings enough)
		if chosen.size() >= on_side:
			break
		var clash := false
		for other in chosen:
			clash = clash or other[0] == t[0]
		if not clash:
			chosen.append(t)
	for t in turnings:
		if chosen.size() >= on_side:
			break
		if not chosen.has(t):
			chosen.append(t)
	for t in chosen:
		_add_door(t[0], t[1], false)


func _add_door(a: Vector2i, b: Vector2i, on_path: bool) -> void:
	var problem := _problem()
	for attempt in 30:  # (no two doors with the same problem)
		var same := false
		for d in doors:
			same = same or text(d["problem"]) == text(problem)
		if not same:
			break
		problem = _problem()
	doors.append({"a": a, "b": b, "on_path": on_path, "open": false, "problem": problem, "mistakes": 0,
		"tried": []})


## The door in the passage between `a` and `b` (either way round), or -1.
func door_between(a: Vector2i, b: Vector2i) -> int:
	for i in doors.size():
		var d := doors[i]
		if (d["a"] == a and d["b"] == b) or (d["a"] == b and d["b"] == a):
			return i
	return -1


## Theseus can walk from `a` to the neighbouring `b`: no wall, and no door shut.
func can_pass(a: Vector2i, b: Vector2i) -> bool:
	if not neighbours(a).has(b):
		return false
	var i := door_between(a, b)
	return i < 0 or doors[i]["open"]


## Theseus stands on `c`.
func visit(c: Vector2i) -> void:
	visited[c] = true
	if in_room(c):
		reached = true


## A dead end: one way in, and it is not the entrance nor the chamber.
func is_dead_end(c: Vector2i) -> bool:
	return c != start and not in_room(c) and exits(c).size() == 1


func dead_ends() -> int:
	var count := 0
	for y in rows:
		for x in cols:
			if is_dead_end(Vector2i(x, y)):
				count += 1
	return count


# ---------- the problems ----------

## a + b = c, or a − b = c (`plus` false), with the number at `missing` (0: a, 1: b, 2: c) to find.
## Every number is at least 1 and at most `high`; up to 20 the number added or taken away is a single
## digit, and most sums go past ten.
func _problem() -> Dictionary:
	var plus := not take_away or _rng.randi() % 2 == 0
	var a: int
	var b: int
	var c: int
	if high <= 10:
		if plus:
			c = _rng.randi_range(3, high)
			a = _rng.randi_range(1, c - 1)
			b = c - a
		else:
			a = _rng.randi_range(3, high)
			b = _rng.randi_range(1, a - 1)
			c = a - b
	else:
		if plus:
			c = _rng.randi_range(8, high)
			b = _rng.randi_range(maxi(1, c - 19), mini(9, c - 1))
			a = c - b
		else:
			a = _rng.randi_range(8, high)
			b = _rng.randi_range(1, mini(9, a - 1))
			c = a - b
	return {"a": a, "b": b, "c": c, "plus": plus, "missing": _rng.randi_range(0, 2)}


static func answer_of(p: Dictionary) -> int:
	return [p["a"], p["b"], p["c"]][p["missing"]]


## The problem as shown: "3 + ? = 7", or with `filled` in the gap ("3 + 4 = 7").
static func text(p: Dictionary, filled: int = -1) -> String:
	var n: Array = [str(p["a"]), str(p["b"]), str(p["c"])]
	n[p["missing"]] = str(filled) if filled >= 0 else "?"
	return "%s %s %s = %s" % [n[0], "+" if p["plus"] else "−", n[1], n[2]]


## What the left side makes with `guess` in the gap (-1 if it would fall below zero); for a missing
## result, the guess itself.
static func made_with(p: Dictionary, guess: int) -> int:
	if p["missing"] == 2:
		return guess
	var a: int = guess if p["missing"] == 0 else p["a"]
	var b: int = guess if p["missing"] == 1 else p["b"]
	var v := a + b if p["plus"] else a - b
	return v if v >= 0 else -1


## Whether `guess` is too big (1) or too small (-1) for the gap.
static func too_big_or_small(p: Dictionary, guess: int) -> int:
	var right := answer_of(p)
	return 1 if guess > right else -1


## The child gives `number` for door `i`: true opens it; else a mistake.
func answer(i: int, number: int) -> bool:
	var d := doors[i]
	if d["open"]:
		return true
	if number != answer_of(d["problem"]):
		d["mistakes"] += 1
		if not (d["tried"] as Array).has(number):
			(d["tried"] as Array).append(number)
		return false
	d["open"] = true
	opened += 1
	if d["mistakes"] == 0:
		first_try += 1
	return true


func hint_due(i: int) -> bool:
	return doors[i]["mistakes"] >= HINT_AFTER


## The numbers to choose from: 0 up to the level's highest.
func choices() -> Array[int]:
	var out: Array[int] = []
	for n in high + 1:
		out.append(n)
	return out


func level_done() -> bool:
	return reached


## 3 stars for 8 doors in 10 opened at the first try, 2 for half of them, else 1.
func stars() -> int:
	if opened == 0:
		return 1
	var share := float(first_try) / opened
	if share >= 0.8:
		return 3
	return 2 if share >= 0.5 else 1
