extends "res://tests/base_test.gd"
## Il passaggio tra i posti secondo la strada (fx/route_transition.gd): la verità entra dolce,
## le bugie a spirale. E il dialogo che fa cambiare scena: non si rompe niente.

const RouteTransition := preload("res://fx/route_transition.gd")
const Main := preload("res://main.gd")


func after() -> void:
	Main.pending_save = {}
	await super()


func test_la_verita_dolce_le_bugie_a_spirale() -> void:
	var soft := RouteTransition.start(tree, true)
	await tree.process_frame
	assert_false(soft.material.get_shader_parameter(&"spiral"), "la verità: niente spirale")
	var spin := RouteTransition.start(tree, false)
	await tree.process_frame
	assert_true(spin.material.get_shader_parameter(&"spiral"), "le bugie: la spirale")
	for tr in [soft, spin]:
		assert_eq(tr.get_parent(), tree.root, "sulla radice: sopravvive al cambio di scena")
		tr.queue_free()


func test_esce_arriva_e_se_ne_va() -> void:
	var tr := RouteTransition.start(tree, true)
	await tree.process_frame
	await tr.leave(0.1)
	assert_near(tr.progress(), 1.0, 0.01, "uscendo: lo schermo pieno")
	tr.arrive(0.1)
	assert_true(await wait_signal(tr.arrived, 3.0), "arriva")
	await tree.process_frame
	assert_false(is_instance_valid(tr), "e si libera da sola")


func test_un_dialogo_che_cambia_scena_non_si_rompe() -> void:
	Main.pending_save = {"place": "Her Room", "flags": {"woke_up": true, "talk_learned": true, "knock_over": true,
		"prologue_done": true}}
	var main: Node = add_scene("res://main.tscn")
	await tree.process_frame
	main.music.stop()
	var talk: Node = main.talk
	var finished := [false]
	talk.talk_finished.connect(func(_id: String) -> void: finished[0] = true)
	talk.talk("window")
	for i in 400:
		await tree.process_frame
		var box = talk.box
		if not is_instance_valid(box):
			break
		box.sound = false
		if box.waiting or box.text_label.is_typing:
			box.advance()
	tree.root.remove_child(main)                     # come un cambio di scena a metà
	for i in 4:
		await tree.physics_frame
	assert_false(finished[0], "fuori dall'albero non finisce niente (e non si rompe)")
	tree.root.add_child(main)


func test_il_cartello_sul_buio() -> void:
	var tr: CanvasLayer = RouteTransition.start(tree, true)
	await tr.leave(0.05)
	await tr.card("Chapter 1", "Two leaves.", 0.05)
	var texts: Array = []
	for child in tr.get_children():
		if child is Label:
			texts.append(child.text)
	assert_eq(texts, ["Chapter 1", "Two leaves."], "il titolo e la riga")
	tr.queue_free()
