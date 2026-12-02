extends Node
## Renders the menus for a visual check: the title screen, Settings, the world map (and a locked land's
## message), the map of Greece and each of its areas. Needs a window (not --headless):
##   godot --path . res://tests/screenshots.tscn -- --out=C:/path/to/folder [--size=1280x720] [--lang=en]
## (A phone held sideways is about 915x412, a tablet 1024x768.)

var _out := "user://screens"
var _size := Vector2i(1280, 720)


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out = arg.substr(6)
		elif arg.begins_with("--size="):
			var wh := arg.substr(7).split("x")
			_size = Vector2i(int(wh[0]), int(wh[1]))
	DirAccess.make_dir_recursive_absolute(_out)
	var stand_in := Node.new()  # this node stays while the screens change
	get_tree().root.add_child.call_deferred(stand_in)
	await get_tree().process_frame
	get_tree().current_scene = stand_in
	for arg in OS.get_cmdline_user_args():  # --lang=bg / en (default: the game's first language)
		if arg.begins_with("--lang="):
			App.language = arg.substr(7)
	TranslationServer.set_locale(App.language)
	get_window().min_size = Vector2i(200, 200)
	get_window().size = _size
	await _wait(0.4)
	var tag := "%dx%d_%s" % [_size.x, _size.y, App.language]

	get_tree().change_scene_to_file(App.MAIN_MENU)
	await _wait(0.6)
	await _shot("1_title_%s" % tag)
	get_tree().current_scene.call("_open_settings")
	await _wait(0.3)
	await _shot("2_settings_%s" % tag)
	App.go(App.WORLD_MAP)
	await _wait(0.6)
	await _shot("3_world_%s" % tag)
	(_find(MapView) as MapView).marker("egyptian").pressed.emit()
	await _wait(0.4)
	await _shot("4_world_locked_%s" % tag)
	App.open_mythology("greek")
	await _wait(0.6)
	await _shot("5_greece_%s" % tag)
	for a: Dictionary in Catalog.realm("greek")["areas"]:
		App.open_area(a["id"])
		await _wait(0.5)
		await _shot("6_area_%s_%s" % [a["id"], tag])
		App.back()
		await _wait(0.3)
	# Zeus' Thunderbolts: the clouds, two wrong taps (the hint glows), a right one (the thunderbolt)
	App.voice_on = false
	App.area_id = "arithmetic"
	App.use_progress_file("user://screenshot_progress.cfg")  # (the player's best scores are left alone)
	App.go("res://scenes/games/zeus_thunderbolts.tscn")
	await _wait(0.6)
	await _shot("7_thunderbolts_choose_%s" % tag)
	var game := get_tree().current_scene
	game.call("_start", 60)
	await _wait(0.8)
	await _shot("7_thunderbolts_announce_%s" % tag)
	await _wait(2.0)
	await _shot("7_thunderbolts_clouds_%s" % tag)
	var rules: ThunderboltRules = game.get("_rules")
	var right: NumberCloud = null
	for c: NumberCloud in game.get("_clouds"):
		if c.value == rules.answer():
			right = c
	for c: NumberCloud in game.get("_clouds"):
		if c != right:
			c.pressed.emit()
			c.pressed.emit()
			break
	await _wait(0.15)
	await _shot("7_thunderbolts_wrong_%s" % tag)
	await _wait(0.6)
	right.pressed.emit()
	await _wait(0.12)
	await _shot("7_thunderbolts_strike_%s" % tag)
	for k in 3:  # on to the rounds that ask for the smallest
		await _wait(1.5)
		for c: NumberCloud in game.get("_clouds"):
			if c.value == rules.answer() and not c.disabled:
				c.pressed.emit()
				break
	await _wait(3.2)
	await _shot("7_thunderbolts_smallest_%s" % tag)
	game.set("_time_left", 9.5)  # the last seconds (the clock turns orange), then the end
	await _wait(1.0)
	await _shot("7_thunderbolts_hurry_%s" % tag)
	game.set("_time_left", 0.3)
	await _wait(1.0)
	await _shot("7_thunderbolts_results_%s" % tag)
	# the sum games: one sum, then two sums with a wrong one showing what it makes
	game.call("_choose_time")
	await _wait(0.3)
	await _shot("7_thunderbolts_games_%s" % tag)
	for mode in [ThunderboltRules.Mode.ONE_SUM, ThunderboltRules.Mode.TWO_SUMS]:
		game.call("_start", 60, mode)
		await _wait(2.6)
		await _shot("7_thunderbolts_sums%d_%s" % [mode, tag])
	rules = game.get("_rules")
	for c: NumberCloud in game.get("_clouds"):
		if c.value != rules.answer():
			c.pressed.emit()
			break
	await _wait(0.5)
	await _shot("7_thunderbolts_sum_wrong_%s" % tag)
	# Olive Harvest: the levels, filling the basket, counting together, the goat, the baskets, to 20
	App.go("res://scenes/games/olive_harvest.tscn")
	await _wait(0.6)
	await _shot("8_olives_levels_%s" % tag)
	var olives := get_tree().current_scene
	olives.call("_start", 0)
	await _wait(0.5)
	var orules: OliveRules = olives.get("_rules")
	var tree: BaseButton = null
	for c in olives.find_children("*", "", true, false):
		if c.get_meta("role", "") == "tree":
			tree = c
	for k in orules.target + 1:
		tree.pressed.emit()
	await _wait(0.25)
	await _shot("8_olives_count_flying_%s" % tag)
	await _wait(0.8)
	await _shot("8_olives_count_%s" % tag)
	for c in olives.find_children("*", "Button", true, false):
		if (c as Button).text == tr("Done"):
			c.pressed.emit()
	await _wait(2.0)
	await _shot("8_olives_counting_together_%s" % tag)
	olives.call("_start", 1)
	await _wait(0.6)
	await _shot("8_olives_match_%s" % tag)
	olives.call("_start", 2)
	await _wait(0.6)
	await _shot("8_olives_add_%s" % tag)
	olives.call("_start", 3)
	await _wait(2.6)
	await _shot("8_olives_goat_eating_%s" % tag)
	await _wait(2.5)
	await _shot("8_olives_goat_%s" % tag)
	olives.call("_start", 4)
	await _wait(0.4)
	olives.call("_drop_ten")
	await _wait(1.3)
	tree = null
	for c in olives.find_children("*", "", true, false):
		if c.get_meta("role", "") == "tree" and not c.is_queued_for_deletion():
			tree = c
	for k in 3:
		tree.pressed.emit()
	await _wait(0.9)
	await _shot("8_olives_tens_%s" % tag)
	orules = olives.get("_rules")
	orules.order_index = OliveRules.ORDERS - 1
	orules.coins = OliveRules.ORDERS - 1
	orules.first_try = 6
	olives.call("_check", orules.target, olives.get("_basket"))
	await _wait(2.4)
	await _shot("8_olives_done_%s" % tag)
	# Demeter's Harvest: the levels, a problem, a tablet carried, a wrong one, Demeter's help, solved, each level
	App.go("res://scenes/games/demeter_harvest.tscn")
	await _wait(0.6)
	await _shot("9_harvest_levels_%s" % tag)
	var harvest := get_tree().current_scene
	harvest.call("_start", 0)
	await _wait(0.8)
	await _shot("9_harvest_problem_%s" % tag)
	var hrules: HarvestRules = harvest.get("_rules")
	var htablets: Array = (harvest.get("_tablets") as Array).filter(func(t: DragTablet) -> bool: return t.value != hrules.answer)
	var carried: DragTablet = htablets[0]
	carried.dragging = true
	carried.z_index = 10
	carried.position = (harvest.get("_scale") as HarvestScale).slot_rect().get_center() + Vector2(-80, -60)
	await _shot("9_harvest_carry_%s" % tag)
	carried.dragging = false
	carried.z_index = 0
	harvest.call("_send", carried)
	await _wait(1.6)
	await _shot("9_harvest_wrong_%s" % tag)
	await _wait(2.3)
	await _shot("9_harvest_count_alone_%s" % tag)
	harvest.call("_send", htablets[1])
	await _wait(3.9 + 1.6 + hrules.answer * 0.4)
	await _shot("9_harvest_help_%s" % tag)
	await _wait(hrules.answer * 0.3 + 1.0)
	await _shot("9_harvest_help_done_%s" % tag)
	for t: DragTablet in harvest.get("_tablets"):
		if t.value == hrules.answer:
			harvest.call("_send", t)
	await _wait(1.7)
	await _shot("9_harvest_solved_%s" % tag)
	for level in [1, 2, 3, 4]:
		harvest.call("_start", level)
		await _wait(0.8)
		await _shot("9_harvest_level%d_%s" % [level + 1, tag])
	harvest.call("_start", 2)  # the missing number, with Demeter's help
	await _wait(0.5)
	hrules = harvest.get("_rules")
	htablets = (harvest.get("_tablets") as Array).filter(func(t: DragTablet) -> bool: return t.value != hrules.answer)
	harvest.call("_send", htablets[0])
	await _wait(3.9)
	harvest.call("_send", htablets[1])
	await _wait(3.9 + 1.6 + (hrules.answer + 1) * 0.7 + 0.3)
	await _shot("9_harvest_help_missing_%s" % tag)
	hrules.round_index = HarvestRules.ROUNDS
	harvest.call("_next_round")
	await _wait(1.0)
	await _shot("9_harvest_done_%s" % tag)
	# The Muses' Words: the games, a picture and five words, a wrong word, a word and four pictures
	App.go("res://scenes/games/muses_words.tscn")
	await _wait(0.6)
	await _shot("10_words_games_%s" % tag)
	var words := get_tree().current_scene
	words.call("_start", 60, WordRules.Mode.FIND_WORD)
	await _wait(0.4)
	await _shot("10_words_find_word_%s" % tag)
	var wrules: WordRules = words.get("_rules")
	for c: WordCard in words.get("_cards"):
		if c.text != wrules.answer():
			c.pressed.emit()
			break
	await _wait(0.3)
	await _shot("10_words_wrong_%s" % tag)
	words.call("_start", 60, WordRules.Mode.FIND_PICTURE)
	await _wait(0.4)
	await _shot("10_words_find_picture_%s" % tag)
	# Aeolus' Balloons: the levels, a row of eight, one picked, the hint, the end
	App.go("res://scenes/games/aeolus_balloons.tscn")
	await _wait(0.6)
	await _shot("11_balloons_levels_%s" % tag)
	var balloons := get_tree().current_scene
	balloons.call("_start", 1)
	await _wait(0.5)
	await _shot("11_balloons_row_%s" % tag)
	(balloons.get("_balloons") as Array)[2].pressed.emit()
	balloons.call("_hint")
	await _wait(0.3)
	await _shot("11_balloons_hint_%s" % tag)
	var brules: BalloonRules = balloons.get("_rules")
	while not brules.is_sorted():
		var at := brules.hint()
		brules.swap(at)
	balloons.call("_build_balloons")
	await _wait(0.2)
	balloons.call("_celebrate")
	await _wait(2.4)
	await _shot("11_balloons_done_%s" % tag)
	# Hercules' Leaps: the levels, a question, a sign chosen, a wrong answer with the hint, in the air
	App.go("res://scenes/games/hercules_leaps.tscn")
	await _wait(0.6)
	await _shot("12_leaps_levels_%s" % tag)
	var leaps := get_tree().current_scene
	leaps.call("_start", 1)
	await _wait(0.4)
	await _shot("12_leaps_question_%s" % tag)
	var lrules: LeapRules = leaps.get("_rules")
	var right_sign: NumberTablet = leaps.get("_plus") if lrules.needed_sign() > 0 else leaps.get("_minus")
	right_sign.pressed.emit()
	await _wait(0.2)
	await _shot("12_leaps_sign_%s" % tag)
	var ldigits: Array = leaps.get("_digits")
	ldigits[(lrules.needed_amount() + 1) % 10].pressed.emit()
	right_sign.pressed.emit()
	ldigits[(lrules.needed_amount() + 2) % 10].pressed.emit()
	await _wait(0.3)
	await _shot("12_leaps_hint_%s" % tag)
	right_sign.pressed.emit()
	ldigits[lrules.needed_amount()].pressed.emit()
	await _wait(0.4)
	await _shot("12_leaps_air_%s" % tag)
	await _wait(0.5)
	await _shot("12_leaps_landed_%s" % tag)
	await _wait(1.8)
	await _shot("12_leaps_next_%s" % tag)
	# The Mosaic of Words: the choices, the cards out of the basket, words found and the hint, the mosaic
	App.go("res://scenes/games/word_mosaic.tscn")
	await _wait(0.6)
	await _shot("13_mosaic_choose_%s" % tag)
	var mosaic := get_tree().current_scene
	mosaic.call("_choose", "size", 3)
	mosaic.call("_choose", "down", 1)
	mosaic.call("_choose", "letters", 1)
	await _wait(0.2)
	await _shot("13_mosaic_choices_%s" % tag)
	mosaic.call("_start")
	await _wait(0.5)
	await _shot("13_mosaic_basket_%s" % tag)
	await _wait(2.2)
	var mrules: MosaicRules = mosaic.get("_rules")
	var mgrid: MosaicGrid = mosaic.get("_grid")
	for i in 3:
		var cells: Array[Vector2i] = []
		cells.assign(mrules.words[i]["cells"])
		mgrid.selected.emit(cells)
	var taken := {}
	for w in mrules.words:
		for c: Vector2i in w["cells"]:
			taken[c] = true
	for y in mrules.rows:
		var wrong := mrules.line(Vector2i(0, y), Vector2i(1, y))
		if not taken.has(wrong[0]) and not taken.has(wrong[1]):
			mgrid.selected.emit(wrong)
			mgrid.selected.emit(wrong)
			break
	await _wait(0.9)
	await _shot("13_mosaic_found_%s" % tag)
	for i in range(3, mrules.words.size()):
		var cells: Array[Vector2i] = []
		cells.assign(mrules.words[i]["cells"])
		mgrid.selected.emit(cells)
	await _wait(1.6)
	await _shot("13_mosaic_opening_%s" % tag)
	await _wait(2.4)
	await _shot("13_mosaic_done_%s" % tag)
	# The Minotaur's Labyrinth: the levels, the start, a door with a wrong number, a door opened, the
	# Minotaur found, the stars
	App.go("res://scenes/games/minotaur_labyrinth.tscn")
	await _wait(0.6)
	await _shot("14_labyrinth_levels_%s" % tag)
	var maze := get_tree().current_scene
	maze.call("_start", 3)
	await _wait(0.5)
	await _shot("14_labyrinth_start_%s" % tag)
	var lab: LabyrinthRules = maze.get("_rules")
	var lboard: LabyrinthBoard = maze.get("_board")
	lboard.tapped.emit(lab.path[-1])
	for k in 200:
		if maze.get("_asking") >= 0:
			break
		await _wait(0.05)
	var lpad: Array = maze.get("_pad")
	var lright := LabyrinthRules.answer_of(lab.doors[0]["problem"])
	(lpad[(lright + 3) % lpad.size()] as NumberTablet).pressed.emit()
	await _wait(0.3)
	await _shot("14_labyrinth_door_%s" % tag)
	(lpad[lright] as NumberTablet).pressed.emit()
	await _wait(1.5)
	await _shot("14_labyrinth_opened_%s" % tag)
	for i in lab.doors.size():
		if lab.doors[i]["on_path"]:
			lab.answer(i, LabyrinthRules.answer_of(lab.doors[i]["problem"]))
	await _wait(0.6)
	maze.call("_close_question")
	lboard.tapped.emit(lab.minotaur)
	for k in 400:
		if lab.reached:
			break
		await _wait(0.05)
	await _wait(0.5)
	await _shot("14_labyrinth_found_%s" % tag)
	await _wait(2.6)
	await _shot("14_labyrinth_done_%s" % tag)
	# Amphion's Lyre: the levels, a tower, a stone chosen with a wrong number and the hint, stones found,
	# a tower built, the end
	App.go("res://scenes/games/amphion_lyre.tscn")
	await _wait(0.6)
	var lyre := get_tree().current_scene
	lyre.call("_choose_option", "size", 2)
	lyre.call("_choose_option", "sign", 1)
	lyre.call("_choose_option", "shape", 1)
	await _wait(0.2)
	await _shot("15_lyre_choices_%s" % tag)
	lyre.call("_start")
	await _wait(0.8)
	await _shot("15_lyre_tower_%s" % tag)
	var prules: PyramidRules = lyre.get("_rules")
	var ptower: PyramidTower = lyre.get("_tower")
	var ppad: Array = lyre.get("_pad")
	var pick := func() -> PyramidStone:
		for st: PyramidStone in ptower.stones:
			if not st.known and prules.is_ready(st.r, st.i):
				return st
		return null
	var first_stone: PyramidStone = pick.call()
	first_stone.pressed.emit()
	(ppad[first_stone.value % 20] as NumberTablet).pressed.emit()
	(ppad[(first_stone.value + 1) % 20] as NumberTablet).pressed.emit()
	await _wait(0.3)
	await _shot("15_lyre_hint_%s" % tag)
	(ppad[first_stone.value - 1] as NumberTablet).pressed.emit()
	await _wait(0.2)
	await _shot("15_lyre_flying_%s" % tag)
	await _wait(0.5)
	for k in 2:
		var st: PyramidStone = pick.call()
		st.pressed.emit()
		(ppad[st.value - 1] as NumberTablet).pressed.emit()
		await _wait(0.7)
	await _shot("15_lyre_found_%s" % tag)
	while not prules.tower_done():
		var st: PyramidStone = pick.call()
		st.pressed.emit()
		(ppad[st.value - 1] as NumberTablet).pressed.emit()
		await _wait(0.7)
	await _wait(2.4)
	await _shot("15_lyre_built_%s" % tag)
	prules.towers_done = PyramidRules.TOWERS
	lyre.call("_level_done")
	await _wait(0.4)
	await _shot("15_lyre_done_%s" % tag)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://screenshot_progress.cfg"))
	get_tree().quit()


func _find(type: Variant) -> Node:
	for n in get_tree().current_scene.find_children("*", "", true, false):
		if is_instance_of(n, type):
			return n
	return null


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_out.path_join(name + ".png"))
