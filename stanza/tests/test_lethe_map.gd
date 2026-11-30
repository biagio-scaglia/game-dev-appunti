extends "res://tests/base_test.gd"
## Il Lete (bere cura tutto e fa dimenticare qualcosa: le stanze della mappa o una frase di
## Selene) e la mappa del dungeon nel menu di pausa.

const ROOTS := "res://forest/zone_roots.tscn"
const WAKE := "res://forest/zone_wake.tscn"
const Main := preload("res://main.gd")
const TILE := 32


func after() -> void:
	tree.paused = false
	Main.pending_save = {}
	await super()


func _zone(flags := {}, path := ROOTS) -> Node2D:
	var all := {"forest_arrived": true, "talk_learned": true, "selene_met": true, "roots_arrived": true,
		"first_enemy_seen": true, "slash_learned": true, "room_entrance": true}
	all.merge(flags, true)
	Main.pending_save = {"zone": "roots" if path == ROOTS else "wake", "entry": "top" if path == ROOTS else "",
		"flags": all, "truth": 2, "learned": ["truth_spark"], "spell": "truth_spark"}
	var zone := add_scene(path, func(n): n.sound = false)
	await tree.process_frame
	for enemy in zone.enemies():
		enemy.queue_free()
	await tree.process_frame
	return zone


func _drive(talk: Node, pick := 0) -> void:
	var seen := false
	for i in 800:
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
	await tree.physics_frame


# --- Il Lete -----------------------------------------------------------------------------------

func test_la_pozza_ce() -> void:
	var zone := await _zone()
	var ids: Array = zone.talk.things.map(func(t): return t["id"])
	assert_true("lethe_pool" in ids, "nella stanza del cuore, una pozza del Lete")


func test_bere_cura_tutto_e_dimentica() -> void:
	var zone := await _zone({"room_heart": true, "room_lanterns": true})
	zone.state.heart = 1
	zone.state.mp = 0
	zone.talk.talk("lethe_pool")
	await _drive(zone.talk, 0)
	assert_eq(zone.state.heart, zone.state.heart_max, "il cuore intero")
	assert_eq(zone.state.mp, zone.state.mp_max, "la luce piena")
	assert_eq(zone.lethe.lethe_drinks(), 1, "un sorso: si conta")
	var forgot_map: bool = zone.lethe.visited_rooms().size() <= 1
	var forgot_selene: bool = int(zone.state.flags.get("selene_forgets", 0)) == 1
	assert_true(forgot_map or forgot_selene, "e qualcosa se n'è andato")


func test_lasciarla_stare() -> void:
	var zone := await _zone()
	zone.state.heart = 1
	zone.talk.talk("lethe_pool")
	await _drive(zone.talk, 1)
	assert_eq(zone.state.heart, 1, "niente")
	assert_eq(zone.lethe.lethe_drinks(), 0, "nessun sorso")


func test_dimenticare_le_stanze() -> void:
	var zone := await _zone({"room_heart": true, "room_lanterns": true, "room_boulder": true})
	var forgot := ""
	for i in 30:                                     # a caso: prima o poi le stanze
		zone.state.flags.merge({"room_heart": true, "room_lanterns": true, "room_boulder": true}, true)
		forgot = zone.lethe.forget()
		if forgot == "map":
			break
	assert_eq(forgot, "map", "le stanze della mappa")
	assert_true(zone.lethe.visited_rooms().size() <= 1, "si ricorda al massimo quella dov'è")


func test_dimenticare_una_frase_di_selene() -> void:
	var zone := await _zone()
	assert_eq(zone.lethe.forget(), "selene", "senza stanze da dimenticare: una frase")
	zone.story.bark("level")
	assert_eq(zone.selene.bark_text(), "", "quella frase non c'è: silenzio")
	assert_eq(int(zone.state.flags.get("selene_forgets", 0)), 0, "una sola")
	zone.story.bark("apple")
	assert_true(zone.selene.bark_text() != "", "la prossima sì")


func test_si_beve_anche_dal_ruscello() -> void:
	var zone := await _zone({}, WAKE)
	zone.state.heart = 1
	zone.talk.talk("lethe")                           # la prima volta: la scelta con Selene
	await _drive(zone.talk, 0)
	zone.talk.talk("lethe")
	await _drive(zone.talk, 0)
	assert_eq(zone.lethe.lethe_drinks(), 1, "dal ruscello della prima radura")
	assert_eq(zone.state.heart, zone.state.heart_max, "cura")


# --- La mappa ---------------------------------------------------------------------------------

func test_i_dati_della_mappa() -> void:
	var zone := await _zone({"room_heart": true})
	var data: Dictionary = zone.map_data()
	assert_eq(data["rooms"].size(), 7, "le sette stanze")
	assert_true(data["doors"].size() >= 6, "i passaggi tra loro")
	var seen: Array = data["rooms"].filter(func(r): return r["seen"]).map(func(r): return r["id"])
	assert_true("heart" in seen and "entrance" in seen, "quelle viste")
	assert_false("buried" in seen, "non quelle no")
	assert_true(data["hero"] is Vector2, "dove sta Lethe")
	assert_true(data["rest"] is Vector2, "il riposo")
	assert_eq(data["boss_room"], "arena", "l'arena")


func test_la_mappa_nel_menu() -> void:
	var zone := await _zone({"room_heart": true})
	var menu: CanvasLayer = zone.pause_menu
	menu.open()
	menu.choose(&"map")
	assert_true(menu.map_view.visible, "la pagina della mappa")
	assert_false(menu.map_view.empty.visible, "c'è la mappa")
	assert_true("2 / 7" in menu.map_view.caption.text, "quante stanze ricorda")
	assert_true("lethe_pool" not in menu.map_view.ghosts(), "contorni solo di stanze")
	menu.back()
	assert_false(menu.map_view.visible, "indietro: via")
	menu.close()


func test_fuori_dal_dungeon_niente_mappa() -> void:
	var zone := await _zone({}, WAKE)
	var menu: CanvasLayer = zone.pause_menu
	menu.open()
	menu.choose(&"map")
	assert_true(menu.map_view.empty.visible, "nella foresta non c'è una mappa: solo il sentiero")
	menu.close()
