extends Control
## La mappa (voce "Map" del menu di pausa): le stanze del posto sottoterra che Lethe ricorda
## d'aver visto, i passaggi tra loro, dove sta lei (un punto che batte), il riposo (la cornice
## d'argento), l'uscita (una freccia in su) e, finché il cervo c'è, l'arena segnata di rosso. Le stanze non viste non ci
## sono; quelle accanto a una vista, solo un contorno e "?". Bere dal Lete può cancellarla
## (forest/zone_lethe.gd): la mappa resta com'è, è lei che non si ricorda.
## Fuori dai posti a stanze: una riga sola.
## I dati li prepara chi ospita il menu (forest_zone.gd, map_data()).

const Style := preload("menu_style.gd")

## Pixel per cella, e l'angolo in alto a sinistra della mappa nella pagina.
const CELL := 5
const ORIGIN := Vector2(14, 34)
const FILL := Color(0.15, 0.1, 0.2)
const FILL_HERE := Color(0.28, 0.18, 0.36)
const EDGE := Color(0.5, 0.42, 0.64)
const EDGE_HERE := Color(0.86, 0.72, 1.0)
const GHOST := Color(0.36, 0.3, 0.44, 0.6)
const DOOR := Color(0.62, 0.52, 0.76)
const HERO := Color(0.95, 0.42, 0.56)
const REST := Color(0.92, 0.92, 1.0)
const BOSS := Color(0.85, 0.15, 0.22)
const EXIT := Color(0.7, 0.82, 1.0)

var data := {}
var caption: Label
var empty: Label
var _time := 0.0


func _ready() -> void:
	custom_minimum_size = Vector2(330, 230)
	caption = Style.label("")
	caption.position = Vector2(14, 8)
	add_child(caption)
	empty = Style.label("There is no map of this place. Only the path.", Style.DIM)
	empty.position = Vector2(14, 60)
	add_child(empty)


func refresh(map_data: Dictionary) -> void:
	data = map_data
	var rooms: Array = data.get("rooms", [])
	empty.visible = rooms.is_empty()
	caption.visible = not rooms.is_empty()
	if not rooms.is_empty():
		var seen := rooms.filter(func(r): return r["seen"]).size()
		var here := rooms.filter(func(r): return r["id"] == data.get("current", ""))
		var room_name: String = here[0]["name"] if not here.is_empty() and here[0]["seen"] else "???"
		caption.text = "%s     %d / %d" % [room_name, seen, rooms.size()]
	queue_redraw()


## Quali stanze si vedono come contorno: non viste, ma accanto a una vista.
func ghosts() -> Array:
	var out := []
	var seen := {}
	for r in data.get("rooms", []):
		seen[r["id"]] = r["seen"]
	for d in data.get("doors", []):
		if seen.get(d[0], false) and not seen.get(d[1], false):
			out.append(d[1])
		elif seen.get(d[1], false) and not seen.get(d[0], false):
			out.append(d[0])
	return out


func _process(delta: float) -> void:
	if visible:
		_time += delta
		queue_redraw()


func _cell(c: Vector2) -> Vector2:
	return ORIGIN + c * CELL


func _draw() -> void:
	var rooms: Array = data.get("rooms", [])
	if rooms.is_empty():
		return
	var seen := {}
	for r in rooms:
		seen[r["id"]] = r["seen"]
	var ghost_ids := ghosts()
	for r in rooms:
		var rect: Rect2i = r["rect"]
		var box := Rect2(_cell(Vector2(rect.position) + Vector2(1, 1)), Vector2(rect.size - Vector2i(2, 2)) * CELL)
		if r["seen"]:
			var here: bool = r["id"] == data.get("current", "")
			draw_rect(box, FILL_HERE if here else FILL)
			draw_rect(box, EDGE_HERE if here else EDGE, false, 2.0)
			if r["id"] == data.get("boss_room", "") and data.get("boss_alive", false):
				var c := box.get_center()                 # l'arena: un segno rosso, le corna
				for k in [-6, -3, 3, 6]:
					draw_rect(Rect2(c + Vector2(k, -4 - absf(k) * 0.5), Vector2(2, 6)), BOSS)
				draw_rect(Rect2(c + Vector2(-4, 2), Vector2(8, 4)), BOSS)
		elif r["id"] in ghost_ids:
			draw_rect(box, GHOST, false, 1.0)
			draw_string(Style.FONT, box.get_center() + Vector2(-3, 5), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, GHOST)
	for d in data.get("doors", []):                       # i passaggi tra stanze viste
		if seen.get(d[0], false) and seen.get(d[1], false):
			var at: Vector2 = d[2]
			draw_rect(Rect2(_cell(at) - Vector2(4, 4), Vector2(8, 8)), DOOR)
	var rest: Variant = data.get("rest")
	if rest is Vector2 and _room_seen_at(rest, rooms):
		draw_rect(Rect2(_cell(rest) - Vector2(2, 2), Vector2(5, 5)), REST)
	var exit_at: Variant = data.get("exit")              # l'uscita: una freccia in su
	if exit_at is Vector2 and _room_seen_at(exit_at, rooms):
		var p := _cell(exit_at)
		for k in 4:
			draw_rect(Rect2(p + Vector2(-k - 1, k - 4), Vector2(k * 2 + 2, 1)), EXIT)
		draw_rect(Rect2(p + Vector2(-1, 0), Vector2(2, 4)), EXIT)
	var hero: Variant = data.get("hero")
	if hero is Vector2:
		var beat := 1.0 + 0.35 * maxf(0.0, sin(_time * 6.0))
		var s := 4.0 * beat
		draw_rect(Rect2(_cell(hero) - Vector2(s, s) / 2.0, Vector2(s, s)), HERO)


func _room_seen_at(cell: Vector2, rooms: Array) -> bool:
	for r in rooms:
		if (r["rect"] as Rect2i).has_point(Vector2i(cell.floor())) and r["seen"]:
			return true
	return false
