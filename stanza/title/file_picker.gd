extends Control
## Continue: da quale file si riparte. Una pagina sopra il titolo (come le impostazioni):
## i file salvati, il più recente in cima e segnato, ognuno con dove sta Lethe, il livello, il
## giorno, il tempo di gioco; sotto, per quello scelto, una riga in più (il capitolo, le verità
## e le bugie). Il File 3 non è di Lethe: qui non compare. Esc o Back tornano al titolo.

signal chosen(slot: int)
signal closed

const HeartMenu := preload("res://ui/heart_menu.gd")
const SaveStore := preload("res://menu/save_store.gd")
const SaveView := preload("res://menu/save_view.gd")
const GameState := preload("res://menu/game_state.gd")
const Sfx := preload("res://core/sfx.gd")
const InputSetup := preload("res://core/input_setup.gd")
const MOVE := preload("res://audio/ui_move.wav")
const FONT := preload("res://ui/fonts/kenpixel_high_square.ttf")
const BG := Color(0.03, 0.02, 0.05, 0.94)
const TITLE_COLOR := Color(0.93, 0.9, 1.0)
const HELP_COLOR := Color(0.62, 0.58, 0.74)
const FADE := 0.25
## Dove sta Lethe, in parole: il posto, e nella foresta la zona.
const ZONE_NAMES := {"wake": "the first clearing", "tree": "the dead tree", "roots": "under the roots"}

var sound := true
var title_label: Label
var list: VBoxContainer
var help_label: Label
## slot -> i dati letti (per la riga d'aiuto)
var files := {}


func _init() -> void:
	InputSetup.ensure_actions()                    # "menu" (Esc) per chiudere: il titolo non l'ha ancora
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var bg := ColorRect.new()
	bg.color = BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 12)
	column.custom_minimum_size = Vector2(420, 0)
	center.add_child(column)
	title_label = _label(TITLE_COLOR)
	title_label.text = "Continue from which file?"
	column.add_child(title_label)
	list = HeartMenu.new()
	column.add_child(list)
	help_label = _label(HELP_COLOR)
	help_label.set_meta(&"no_glitch", true)
	column.add_child(help_label)
	list.chosen.connect(_on_chosen)
	list.moved.connect(func() -> void:
		if sound:
			Sfx.play(self, MOVE, 1.0, -10.0)
		_update_help())


static func _label(color: Color) -> Label:
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_override(&"font", FONT)
	label.add_theme_font_size_override(&"font_size", 16)
	label.add_theme_color_override(&"font_color", color)
	return label


## I file salvati (non il File 3), dal più recente.
static func saved_slots() -> Array[int]:
	var out: Array[int] = []
	for slot in range(1, SaveStore.SLOTS + 1):
		if slot != SaveView.CURSED_SLOT and not SaveStore.read(slot).is_empty():
			out.append(slot)
	out.sort_custom(func(a: int, b: int) -> bool:
		return int(SaveStore.read(a).get("saved_at", 0)) > int(SaveStore.read(b).get("saved_at", 0)))
	return out


## Dove sta Lethe in un salvataggio, in parole.
static func where(data: Dictionary) -> String:
	if String(data.get("place", "")) == "The Forest":
		return "The Forest, %s" % ZONE_NAMES.get(String(data.get("zone", "wake")), "somewhere")
	return String(data.get("place", "Her Room"))


static func file_text(slot: int, data: Dictionary, latest: bool) -> String:
	return "File %d   %s   Lv %d   %s%s" % [slot, where(data), int(data.get("level", 1)),
		GameState.format_time(float(data.get("play_time", 0.0))), "   *" if latest else ""]


## La riga in più: il capitolo, le verità e le bugie.
static func detail_text(data: Dictionary) -> String:
	var flags: Dictionary = data.get("flags", {}) if data.get("flags") is Dictionary else {}
	var chapter := "Chapter 1 done" if flags.get("chapter1_done", false) else "Chapter 1"
	if not flags.get("prologue_done", false):
		chapter = "Prologue"
	return "%s.   Day %d.   %d truths, %d lies." % [chapter, int(data.get("day", 1)), int(data.get("truth", 0)),
		int(data.get("lies", 0))]


func is_open() -> bool:
	return visible


func open() -> void:
	files.clear()
	var entries := []
	var slots := saved_slots()
	for i in slots.size():
		var data := SaveStore.read(slots[i])
		files[slots[i]] = data
		entries.append([StringName("slot%d" % slots[i]), file_text(slots[i], data, i == 0)])
	entries.append([&"back", "Back"])
	list.setup(entries, FONT, 16)
	visible = true
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, FADE)
	list.focus_first()
	list.set_active(true)
	_update_help()


func close() -> void:
	list.set_active(false)
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.0, FADE)
	await t.finished
	visible = false
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"menu"):
		get_viewport().set_input_as_handled()
		close()


func _on_chosen(id: StringName) -> void:
	if id == &"back":
		close()
		return
	list.set_active(false)
	chosen.emit(int(String(id).trim_prefix("slot")))


func _update_help() -> void:
	var id := String(list.focused_id())
	if id.begins_with("slot"):
		help_label.text = detail_text(files.get(int(id.trim_prefix("slot")), {}))
	else:
		help_label.text = "Back to the title."
