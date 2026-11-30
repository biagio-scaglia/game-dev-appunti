extends "res://tests/base_test.gd"
## La fine del capitolo 1: la foglia torna all'albero (l'albero fiorisce), le ultime parole, e
## Lethe si risveglia a casa. La stanza è un po' cambiata: la pianta ha una foglia, sulla parete
## il quadro della foresta (com'è andata: verità o bugie) che riporta nella foresta; dalla
## foresta gli specchi riportano a casa.

const TREE := "res://forest/zone_tree.tscn"
const WAKE := "res://forest/zone_wake.tscn"
const ROOM := "res://main.tscn"
const Main := preload("res://main.gd")
const TILE := 32


func after() -> void:
	tree.paused = false
	Main.pending_save = {}
	await super()


func _forest(path: String, flags := {}, extra := {}) -> Node2D:
	var all := {"forest_arrived": true, "talk_learned": true, "selene_met": true, "tree_arrived": true,
		"tree_seen": true, "roots_arrived": true, "first_enemy_seen": true, "slash_learned": true,
		"prologue_done": true}
	all.merge(flags, true)
	var data := {"place": "The Forest", "zone": "tree" if path == TREE else "wake", "entry": "", "flags": all,
		"truth": 4, "lies": 1}
	data.merge(extra, true)
	Main.pending_save = data
	var zone := add_scene(path, func(n): n.sound = false)
	await tree.process_frame
	for enemy in zone.enemies():
		enemy.queue_free()
	await tree.process_frame
	return zone


func _room(flags := {}, extra := {}) -> Node:
	var all := {"woke_up": true, "talk_learned": true, "knock_over": true, "mirror_calling": true,
		"prologue_done": true}
	all.merge(flags, true)
	var data := {"place": "Her Room", "flags": all, "truth": 4, "lies": 1}
	data.merge(extra, true)
	Main.pending_save = data
	var main := add_scene(ROOM)
	await tree.process_frame
	main.music.stop()
	return main


func _drive(talk: Node, pick := 0) -> void:
	var seen := false
	for i in 1200:
		await tree.process_frame
		var box = talk.box
		if not is_instance_valid(box):
			if seen:
				break
			continue
		seen = true
		box.sound = false
		if box.choices_panel.visible:
			box.choose(pick)
		elif box.waiting or box.text_label.is_typing:
			box.advance()
	for i in 3:                                      # talk_finished arriva dopo due frame di fisica
		await tree.physics_frame


func _dead_tree(zone: Node2D) -> Sprite2D:
	for sprite in zone.thing_nodes():
		if String(sprite.get_meta(&"tile")).begins_with("dead_tree"):
			return sprite
	return null


# --- La foglia all'albero -----------------------------------------------------------------------

func test_con_la_foglia_l_obiettivo_e_l_albero() -> void:
	var zone := await _forest(TREE, {"item_leaf": true, "deer_defeated": true})
	assert_eq(zone.story.tree_goal(), zone.story.GOAL_LEAF, "portare la foglia all'albero")


func test_la_foglia_torna_e_il_capitolo_finisce() -> void:
	var zone := await _forest(TREE, {"item_leaf": true, "deer_defeated": true})
	zone.story.pace = 0.05
	zone.story.cut.pace = 0.05
	var home := [""]
	zone.traveled.connect(func(to: String) -> void: home[0] = to)
	zone.talk.talk("dead_tree")
	await _drive(zone.talk)                          # "I brought it back."
	await _drive(zone.talk)                          # le ultime parole
	for i in 400:                                    # la luna lascia lo specchio, la camera torna
		await tree.process_frame
		if zone.story.home_mirror and not zone.hero.frozen:
			break
	assert_true(zone.state.flag("chapter1_done"), "il capitolo è finito")
	assert_eq(_dead_tree(zone).get_meta(&"tile"), "dead_tree_bloom", "l'albero ha due foglie")
	assert_eq(home[0], "", "non si torna da sola")
	assert_true(zone.story.home_mirror != null, "accanto all'albero c'è uno specchio")
	assert_eq(zone.story.tree_goal(), zone.story.GOAL_HOME, "tornare a casa dallo specchio")
	var ids: Array = zone.talk.things.map(func(t): return t["id"])
	assert_true("home_mirror" in ids, "ci si parla")
	zone.talk.talk("home_mirror")
	await _drive(zone.talk, 0)                       # "Go home."
	for i in 100:                                    # l'uscita, il cartello sul buio, l'arrivo
		await tree.create_timer(0.1).timeout
		if home[0] != "":
			break
	assert_eq(home[0], "home", "e si torna a casa")
	assert_true(zone.state.flag("came_home"), "la prima volta")
	assert_eq(String(Main.pending_save.get("place", "")), Main.ROOM_PLACE, "nella stanza")
	assert_eq(String(Main.pending_save.get("entry", "")), "chapter_end", "risvegliandosi nel letto")


func test_l_albero_resta_fiorito() -> void:
	var zone := await _forest(TREE, {"chapter1_done": true, "item_leaf": true, "came_home": true})
	assert_eq(_dead_tree(zone).get_meta(&"tile"), "dead_tree_bloom", "dopo il capitolo")
	assert_true(zone.story.home_mirror != null, "con lo specchio di casa")
	assert_eq(zone.story.tree_goal(), "", "e niente più da fare qui")


func test_dallo_specchio_di_casa_poi_davanti_al_quadro() -> void:
	var zone := await _forest(TREE, {"chapter1_done": true, "came_home": true})
	var home := [""]
	zone.traveled.connect(func(to: String) -> void: home[0] = to)
	zone.talk.talk("home_mirror")
	await _drive(zone.talk, 0)
	for i in 60:
		await tree.create_timer(0.1).timeout
		if home[0] != "":
			break
	assert_eq(home[0], "home", "Go home")
	assert_eq(String(Main.pending_save.get("entry", "")), Main.PAINTING_ENTRY, "davanti al quadro, non nel letto")


# --- La stanza al ritorno ---------------------------------------------------------------------------

func test_a_casa_la_stanza_e_cambiata() -> void:
	var main := await _room({"chapter1_done": true}, {"entry": "chapter_end"})
	var wall: TileMapLayer = main.room.wall_layer
	var data: Dictionary = main.room.data
	var painting: Array = data["tiles"]["forest_painting"]["atlas"]
	assert_eq(wall.get_cell_atlas_coords(Main.PAINTING_CELL), Vector2i(painting[0], painting[1]), "il quadro sulla parete")
	var plant: Array = data["tiles"]["plant_leaf"]["atlas"]
	assert_eq(main.room.object_layer.get_cell_atlas_coords(Main.PLANT_CELL), Vector2i(plant[0], plant[1]),
		"la pianta ha una foglia")
	var ids: Array = main.talk.things.map(func(t): return t["id"])
	assert_true("forest_painting" in ids, "col quadro si parla")
	assert_false(main.prologue.mirror_calling, "lo specchio non chiama più")
	assert_eq(main.prologue.current_objective(), "", "la stanza è tranquilla")


func test_il_quadro_dice_com_e_andata() -> void:
	var truth := await _room({"chapter1_done": true}, {"truth": 5, "lies": 1})
	assert_eq(truth.painting_tile(), "forest_painting", "con la verità: la notte blu, le due foglie")
	var lies := await _room({"chapter1_done": true}, {"truth": 1, "lies": 5})
	assert_eq(lies.painting_tile(), "forest_painting_lie", "con le bugie: grigio, solo il rosso")


func test_dal_quadro_si_arriva_sul_pavimento_libero_e_ci_si_parla_di_fronte() -> void:
	var main := await _room({"chapter1_done": true}, {"entry": Main.PAINTING_ENTRY})
	var RoomThings := preload("res://world/room_things.gd")
	var Layout := preload("res://world/room_layout.gd")
	var feet: Vector2 = main.hero.global_position - main.room.global_position
	for thing in RoomThings.build(main.room.data, PackedStringArray(Layout.OBJECTS.map(func(o): return o[0]))):
		assert_false(thing["rect"].has_point(feet), "non dentro: " + thing["id"])
	for col in [Main.PAINTING_CELL.x, Main.PAINTING_CELL.x + 1]:
		var below := (Vector2(col, Main.PAINTING_CELL.y + 2) + Vector2(0.5, 0.5)) * TILE
		assert_eq(RoomThings.in_front(main.talk.things, below, Vector2.UP), "forest_painting",
			"di fronte, dalla colonna %d" % col)


func test_prima_del_capitolo_niente_quadro() -> void:
	var main := await _room()
	var ids: Array = main.talk.things.map(func(t): return t["id"])
	assert_false("forest_painting" in ids, "niente quadro")


func test_il_quadro_porta_nella_foresta() -> void:
	var main := await _room({"chapter1_done": true})
	main.enter_painting()
	await tree.create_timer(1.5).timeout
	assert_eq(String(Main.pending_save.get("place", "")), "The Forest", "nella foresta")
	assert_eq(String(Main.pending_save.get("zone", "")), "tree", "dall'albero")
	assert_eq(String(Main.pending_save.get("entry", "")), Main.PAINTING_ENTRY, "dal quadro")


func test_dal_quadro_si_arriva_davanti_all_albero() -> void:
	var zone := await _forest(TREE, {"chapter1_done": true}, {"entry": "painting"})
	var expected: Vector2 = (Vector2(zone.layout_value("ENTRIES", {})["painting"]) + Vector2(0.5, 0.5)) * TILE
	assert_true(zone.hero.global_position.distance_to(expected) < 2.0, "sul sentiero davanti all'albero")


func test_gli_specchi_riportano_a_casa() -> void:
	var zone := await _forest(WAKE, {"chapter1_done": true})
	var home := [""]
	zone.traveled.connect(func(to: String) -> void: home[0] = to)
	zone.talk.talk("mirror")
	await _drive(zone.talk, 0)
	for i in 200:
		await tree.process_frame
		if home[0] != "":
			break
	assert_eq(home[0], "home", "Go home")
	assert_eq(String(Main.pending_save.get("entry", "")), Main.PAINTING_ENTRY, "davanti al quadro")


# --- L'epilogo in camera (senza Selene) -------------------------------------------------------------

func test_l_epilogo_guardare_bussano_fine_dell_atto() -> void:
	var main := await _room({"chapter1_done": true})
	var epilogue: Node = main.epilogue
	assert_true(epilogue != null, "dopo il capitolo c'è l'epilogo")
	epilogue.pace = 0.05
	assert_true("Look around (0/3)" in epilogue.current_objective(), "guardare la stanza")
	assert_true(main.get_node_or_null("Selene") == null, "Selene non c'è")
	main.knock.sound = false
	for id in ["window", "wall_calendar", "dead_plant"]:
		main.talk.talk(id)
		await _drive(main.talk)
	assert_true("3/3" in epilogue.current_objective() or main.knock.knocking, "guardate tre cose")
	for i in 600:
		await tree.process_frame
		if main.knock.knocking:
			break
	assert_true(main.knock.knocking, "bussano")
	assert_eq(epilogue.current_objective(), epilogue.GOAL_DOOR, "qualcuno è alla porta")
	var truth: int = main.state.truth
	main.talk.talk("door")
	await _drive(main.talk, 0)                     # "I went somewhere. I think."
	assert_eq(main.state.truth, truth + 1, "la verità alla voce")
	assert_true(await wait_signal(epilogue.act_ended, 10.0), "la fine dell'atto")
	assert_true(main.state.flag("act1_done"), "si ricorda")
	assert_false(main.hero.frozen, "e si resta in camera, liberi")


func test_prima_della_fine_dell_atto_il_quadro_aspetta() -> void:
	var main := await _room({"chapter1_done": true})
	Main.pending_save = {}
	main.talk.talk("forest_painting")
	await _drive(main.talk, 0)
	assert_true(Main.pending_save.is_empty(), "non si entra ancora")
	var done := await _room({"chapter1_done": true, "act1_done": true, "act1_knock_over": true})
	done.talk.talk("forest_painting")
	await _drive(done.talk, 0)
	await tree.create_timer(1.5).timeout
	assert_eq(String(Main.pending_save.get("zone", "")), "tree", "dopo sì")


# --- Uscire dalla caverna ------------------------------------------------------------------------------

func test_con_la_foglia_si_risale() -> void:
	Main.pending_save = {"zone": "roots", "entry": "top", "flags": {"forest_arrived": true, "selene_met": true,
		"roots_arrived": true, "heart_seen": true, "gate_thorns": true, "key_old_key": true, "door_bedroom": true,
		"lanterns_lit": true, "deer_defeated": true, "item_leaf": true}}
	var zone: Node2D = add_scene("res://forest/zone_roots.tscn", func(n): n.sound = false)
	await tree.process_frame
	assert_eq(zone.story.roots_goal(), zone.story.GOAL_CLIMB, "risalire dalle radici")
	assert_true(zone.map_data()["exit"] is Vector2, "la mappa segna l'uscita")
	var exits: Array = zone.exits()
	assert_eq(exits.size(), 1, "l'uscita c'è")
	assert_eq(String(exits[0].get_meta(&"to_zone")), "tree", "porta all'albero")
