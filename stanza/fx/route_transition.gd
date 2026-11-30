extends CanvasLayer
## Il passaggio da un posto all'altro (una zona, la stanza, il quadro), secondo la strada di
## Lethe (più verità o più bugie):
## - la verità: un ingresso dolce, a forma di luna. La scena resta dentro una luna che si
##   stringe, diventa uno spicchio sottile nel blu della notte (un alone pallido sul bordo) e si
##   chiude; dall'altra parte la luna si riapre sulla scena nuova.
## - le bugie: una spirale. L'immagine si avvita verso il centro, si scurisce e arrossa fino al
##   nero; dall'altra parte la scena si srotola fuori dal vortice.
## Sta sulla radice dell'albero (non nella scena): sopravvive al cambio di scena.
## Uso: var tr := RouteTransition.start(get_tree(), truth); await tr.leave(); (cambio scena);
## tr.arrive()  (si libera da sola quando ha finito). card(): un cartello sul buio, tra le due.

signal left
signal arrived

const SHADER := """
shader_type canvas_item;
uniform sampler2D screen : hint_screen_texture, filter_linear_mipmap;
uniform float t = 0.0;
uniform bool spiral = false;
const float ASPECT = 16.0 / 9.0;
void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 d = uv - vec2(0.5);
	d.x *= ASPECT;
	float r = length(d);
	vec3 col;
	if (spiral) {
		// le bugie: si avvita verso il centro, più stretta in mezzo; scurisce, arrossa
		float twist = t * 9.0 * (1.0 - smoothstep(0.0, 0.9, r));
		float s = sin(twist), c = cos(twist);
		vec2 q = vec2(d.x * c - d.y * s, d.x * s + d.y * c) * (1.0 + t * 0.6);
		q.x /= ASPECT;
		col = texture(screen, q + vec2(0.5)).rgb;
		float grey = dot(col, vec3(0.3, 0.59, 0.11));
		col = mix(col, vec3(grey * 0.9, grey * 0.25, grey * 0.3), t * 0.8);
		col *= 1.0 - smoothstep(0.1, 1.0, t + r * 0.4 * t);
	} else {
		// la verità: la scena resta dentro una luna che si stringe e diventa uno spicchio, nel
		// blu della notte, con un alone pallido sul bordo; poi si chiude
		col = texture(screen, uv).rgb;
		vec3 night = vec3(0.03, 0.035, 0.09);
		float R = mix(1.15, 0.0, t);
		float moon = 1.0 - smoothstep(R - 0.008, R + 0.008, r);
		vec2 off = vec2(1.0, -0.35) * R * mix(3.0, 0.32, t);
		float bite = 1.0 - smoothstep(R * 0.93 - 0.008, R * 0.93 + 0.008, length(d - off));
		float seen = moon * (1.0 - bite);
		float rim = exp(-abs(r - R) * 60.0) * (1.0 - bite) * smoothstep(0.0, 0.15, t) * (1.0 - smoothstep(0.85, 1.0, t));
		col = mix(night, col, seen) + vec3(0.6, 0.68, 1.0) * rim * 0.8;
	}
	COLOR = vec4(col, 1.0);
}
"""
const LEAVE := 1.1
const ARRIVE := 1.2

var truth := true
var rect: ColorRect
var material: ShaderMaterial


static func start(tree: SceneTree, by_truth: bool) -> CanvasLayer:
	var fade: CanvasLayer = load("res://fx/route_transition.gd").new()
	fade.truth = by_truth
	tree.root.add_child(fade)
	return fade


func _init() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	rect = ColorRect.new()
	rect.size = Vector2(640, 360)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	material = ShaderMaterial.new()
	var shader := Shader.new()
	shader.code = SHADER
	material.shader = shader
	material.set_shader_parameter(&"spiral", not truth)
	material.set_shader_parameter(&"t", 0.0)
	rect.material = material
	add_child(rect)


func progress() -> float:
	return float(material.get_shader_parameter(&"t"))


## Si esce: da 0 a 1 (alla fine lo schermo è pieno: bianco o nero).
func leave(time := LEAVE) -> void:
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void: material.set_shader_parameter(&"t", v), 0.0, 1.0, time) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished
	left.emit()


## Si arriva (dopo il cambio di scena): aspetta che la scena nuova si disegni, poi da 1 a 0, e
## si libera.
func arrive(time := ARRIVE) -> void:
	for i in 3:
		await get_tree().process_frame
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void: material.set_shader_parameter(&"t", v), 1.0, 0.0, time) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished
	arrived.emit()
	queue_free()


## Un cartello sul buio, tra l'uscita e l'arrivo (la fine del capitolo): il titolo e una riga.
## Svanisce con l'arrivo.
func card(title: String, line: String, hold := 2.4) -> void:
	var font := load("res://ui/fonts/kenpixel_high_square.ttf") as Font
	var labels: Array[Label] = []
	for i in 2:
		var l := Label.new()
		l.text = [title, line][i]
		l.add_theme_font_override(&"font", font)
		l.add_theme_font_size_override(&"font_size", 16)
		l.add_theme_color_override(&"font_color", [Color(0.88, 0.9, 1.0), Color(0.55, 0.6, 0.8)][i])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.size = Vector2(640, 24)
		l.position = Vector2(0, 160 + i * 26)
		l.modulate.a = 0.0
		add_child(l)
		labels.append(l)
	var tw := create_tween()
	for l in labels:
		tw.tween_property(l, "modulate:a", 1.0, 0.8)
	tw.tween_interval(hold)
	tw.tween_property(labels[0], "modulate:a", 0.0, 0.8)
	tw.parallel().tween_property(labels[1], "modulate:a", 0.0, 0.8)
	await tw.finished
