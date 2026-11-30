extends Node
## Il Lete in una zona (forest_zone.gd lo monta come "Lethe"; vault: "Il Lete"). Ai bordi del
## Lete (il ruscello della prima radura, le pozze del dungeon) Lethe può bere, sempre, senza
## conferme dure: deve essere facile, come le bugie. Dai dialoghi: drink_lethe().
## - Cura tutto, subito: il cuore intero, la luce piena.
## - Ma qualcosa si dimentica, a caso tra le cose che ci sono adesso (il capitolo 1 ne ha poche):
##   le stanze sulla mappa del dungeon (tornano bianche; entrando, il nome compare di nuovo come
##   la prima volta), oppure la prossima battuta di Selene, che non c'è (silenzio). Il gioco non
##   lo dice: lo fa vedere.
## - Ogni sorso conta ("lethe_drinks"): tanta acqua porta al finale dell'oblio.
## Accanto alle pozze (il tile "lethe_pool") un carillon dolce, in loop, e un filo di nebbia:
## è la cosa più bella del dungeon, apposta.
## Simbolo, mai scena (vault: "Temi delicati"): niente qui mostra altro che acqua e un attimo
## di quiete che costa.

signal drank(forgot: String)

const Sfx := preload("res://core/sfx.gd")
const HUM := preload("res://audio/lethe_hum.wav")
const DRINK := preload("res://audio/lethe_drink.wav")
const POOL := "lethe_pool"

var zone: Node2D


func state() -> RefCounted:
	return zone.state


func setup(zone_node: Node2D) -> void:
	zone = zone_node
	for sprite in zone.thing_nodes():
		if sprite.get_meta(&"tile") == POOL:
			_dress_pool(sprite)


## Per i dialoghi: quante volte ha bevuto.
func lethe_drinks() -> int:
	return int(state().flags.get("lethe_drinks", 0))


## Dai dialoghi: beve. Cura tutto e dimentica qualcosa. Ritorna cosa ("map" o "selene").
func drink_lethe() -> String:
	state().flags["lethe_drinks"] = lethe_drinks() + 1
	state().heal(state().heart_max)
	zone.hud.show_heart(state().heart, state().heart_max)
	if zone.light:
		zone.light.restore()
	if zone.sound:
		Sfx.play(zone, DRINK, 1.0, -4.0)
	_wash()
	var forgot := forget()
	drank.emit(forgot)
	return forgot


## Cosa si dimentica: a caso tra quello che c'è da dimenticare.
func forget() -> String:
	var options := ["selene"]
	if visited_rooms().size() > 1:
		options.append("map")
	var pick: String = options[randi() % options.size()]
	match pick:
		"map":
			var here := String(zone.rooms.current) if zone.rooms else ""
			for id in visited_rooms():
				if id != here:
					state().flags.erase("room_" + id)
		"selene":
			state().flags["selene_forgets"] = int(state().flags.get("selene_forgets", 0)) + 1
	return pick


## Le stanze di questa zona che Lethe ricorda d'aver visto.
func visited_rooms() -> Array[String]:
	var out: Array[String] = []
	for room in zone.layout_value("ROOMS"):
		if state().flag("room_" + String(room[0])):
			out.append(String(room[0]))
	return out


## Il sorso: lo schermo si lava di un azzurro pallido, piano, e torna.
func _wash() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 60
	var rect := ColorRect.new()
	rect.color = Color(0.7, 0.78, 0.95, 0.0)
	rect.size = Vector2(640, 360)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(rect)
	zone.add_child(layer)
	var t := rect.create_tween()
	t.tween_property(rect, "color:a", 0.45, 0.6).set_trans(Tween.TRANS_SINE)
	t.tween_property(rect, "color:a", 0.0, 1.6).set_trans(Tween.TRANS_SINE)
	t.tween_callback(layer.queue_free)


## La pozza: il carillon (si sente solo vicino) e la nebbia che sale piano dall'acqua.
func _dress_pool(sprite: Sprite2D) -> void:
	var center := ZoneDressingRect.center(sprite)
	if zone.sound:
		var hum := AudioStreamPlayer2D.new()
		var stream: AudioStreamWAV = HUM.duplicate()
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = int(stream.get_length() * stream.mix_rate)
		hum.stream = stream
		hum.volume_db = -10.0
		hum.max_distance = 300.0
		hum.position = center
		zone.add_child(hum)
		hum.play()
	var mist := CPUParticles2D.new()
	mist.amount = 10
	mist.lifetime = 4.0
	mist.preprocess = 4.0
	mist.local_coords = false
	mist.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	mist.emission_rect_extents = Vector2(20, 8)
	mist.direction = Vector2.UP
	mist.spread = 20.0
	mist.gravity = Vector2(0, -4)
	mist.initial_velocity_min = 2.0
	mist.initial_velocity_max = 6.0
	mist.scale_amount_min = 2.0
	mist.scale_amount_max = 4.0
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
	ramp.colors = PackedColorArray([Color(0.7, 0.75, 0.95, 0.0), Color(0.7, 0.75, 0.95, 0.18),
		Color(0.7, 0.75, 0.95, 0.0)])
	mist.color_ramp = ramp
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	mist.material = mat
	mist.position = center
	mist.z_index = 2
	zone.add_child(mist)


## Il centro di una cosa del mondo (pixel), dal suo rettangolo.
class ZoneDressingRect:
	static func center(sprite: Sprite2D) -> Vector2:
		var size := sprite.texture.get_size()
		return sprite.position + Vector2(0, -size.y / 2.0)
