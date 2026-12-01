extends Node2D
## La scheggia dello specchio che cresce, sopra la testa di Lethe: si vede com'era, poi si
## allunga fino a com'è adesso, con un lampo di luna in punta e qualche scheggia che cade.
## Quando la spada cresce con una bugia (stadio) e quando taglia di più col livello (bonus).
##
##   var grow := BladeGrow.new()
##   grow.from_length = BladeGrow.length_for(1, 0)
##   grow.to_length = BladeGrow.length_for(2, 0)
##   hero.add_child(grow)
##
## Disegnata a mano (poligoni, pixel interi): una lama di vetro storta, il filo chiaro da
## un lato, le crepe che aumentano con la lunghezza.

const Sparks := preload("sparks.gd")
const Glow := preload("res://core/glow.gd")

const GLASS := Color(0.62, 0.78, 1.0, 0.85)
const EDGE := Color(0.95, 0.98, 1.0)
const DARK := Color(0.28, 0.36, 0.6)
const CRACK := Color(0.16, 0.2, 0.4, 0.8)
## La lunghezza della lama (pixel) per stadio: scheggia, pugnale, lama. Il livello aggiunge.
const LENGTHS := [12.0, 22.0, 32.0]
const PER_BONUS := 3.0
const HEIGHT := 66.0

var from_length := 12.0
var to_length := 22.0
var pace := 1.0
var length := 0.0
var _light: PointLight2D


static func length_for(stage: int, bonus: int) -> float:
	return LENGTHS[clampi(stage, 0, LENGTHS.size() - 1)] + PER_BONUS * maxi(0, bonus)


func _ready() -> void:
	position = Vector2(0, -HEIGHT)
	z_index = 20
	length = from_length
	scale = Vector2(1, 0)
	modulate.a = 0.0
	_light = Glow.light(Color(0.72, 0.84, 1.0), 0.0, 48.0)
	add_child(_light)
	var t := create_tween()
	t.tween_property(self, "modulate:a", 1.0, 0.2 * pace)
	t.parallel().tween_property(self, "scale", Vector2.ONE, 0.25 * pace).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(0.35 * pace)
	t.tween_method(_set_length, from_length, to_length, 0.6 * pace).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(_light, "energy", 0.9, 0.3 * pace)
	t.tween_callback(_tip_burst)
	t.tween_property(_light, "energy", 0.3, 0.4 * pace)
	t.tween_interval(0.5 * pace)
	t.tween_property(self, "modulate:a", 0.0, 0.4 * pace)
	t.tween_callback(queue_free)


func _set_length(value: float) -> void:
	length = value
	queue_redraw()


## Il lampo in punta e le schegge che cadono: è cresciuta.
func _tip_burst() -> void:
	var shards := Sparks.shards(10)
	shards.position = Vector2(0, -roundf(length))
	add_child(shards)
	shards.emitting = true


func _draw() -> void:
	var l := roundf(length)
	var w := 3.0 + floorf(l / 12.0)            # più lunga, un po' più larga
	# La lama: un trapezio storto che finisce a punta, la base è il pezzo che lei stringe.
	var blade := PackedVector2Array([
		Vector2(-w, 0), Vector2(w - 1, 0), Vector2(w, -l * 0.55), Vector2(1, -l), Vector2(-w + 1, -l * 0.7)])
	draw_colored_polygon(blade, GLASS)
	draw_polyline(PackedVector2Array([Vector2(-w, 0), Vector2(-w + 1, -l * 0.7), Vector2(1, -l)]), EDGE, 1.0)
	draw_polyline(PackedVector2Array([Vector2(w - 1, 0), Vector2(w, -l * 0.55), Vector2(1, -l)]), DARK, 1.0)
	# Le crepe: una ogni dieci pixel di lama (ogni bugia la incrina di più).
	for i in int(l / 10.0):
		var y := -6.0 - i * 9.0
		var dx := -1.0 if i % 2 == 0 else 1.0
		draw_line(Vector2(-dx * (w - 2), y), Vector2(dx, y - 3), CRACK, 1.0)
	# L'impugnatura: un filo scuro avvolto (il filo rosso della scatola, ma spento).
	draw_rect(Rect2(-w - 1, 0, w * 2 + 1, 2), Color(0.42, 0.14, 0.2))
	draw_rect(Rect2(-1, 2, 2, 5), Color(0.3, 0.1, 0.16))
