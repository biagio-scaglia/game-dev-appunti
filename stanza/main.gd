extends Node2D
## La scena principale: la stanza al buio (CanvasModulate), la protagonista al centro,
## l'OST lo-fi in loop, il menu di pausa (Esc o X) e i dialoghi con le cose (Talk, sta
## in fondo alla scena: il suo riquadro si prende l'input prima del menu), e dopo un po'
## qualcuno che bussa alla porta (DoorKnock). Il prologo (prologue/prologue.gd) fa il
## risveglio dopo la cutscene, lo specchio che chiama e la caduta; finito, si torna al
## la foresta (forest/zone_wake.tscn). Qui si conta il tempo di gioco.

const Music := preload("core/music.gd")
const GameState := preload("menu/game_state.gd")
const Prologue := preload("prologue/prologue.gd")
const WorldGrey := preload("fx/world_grey.gd")
const TITLE := "res://title/title_screen.tscn"
const Zones := preload("forest/zones.gd")
const FOREST := "res://forest/zone_wake.tscn"
const ROOM := "res://main.tscn"

@onready var room: Node2D = %Room
@onready var hero: CharacterBody2D = %Protagonista
@onready var music: AudioStreamPlayer = %Music
@onready var pause_menu: CanvasLayer = %PauseMenu
@onready var talk: Node = %Talk
@onready var knock: Node2D = %DoorKnock

var state := GameState.new()

## Il salvataggio da riprendere all'avvio ("Continue" del titolo). Si usa una volta e si svuota.
static var pending_save: Dictionary = {}
## Vero quando si arriva dalla cutscene di New Game: si parte col risveglio.
static var from_opening := false
const Epilogue := preload("prologue/epilogue.gd")
const RouteTransition := preload("fx/route_transition.gd")
## Il nome del posto della stanza nei salvataggi, e dove si torna attraverso il quadro.
const ROOM_PLACE := "Her Room"
## Il quadro della foresta (dopo il capitolo 1): dove sta sulla parete, e la cella della
## pianta col germoglio.
## Il quadro sta tra il calendario e la porta, dove il pavimento davanti è libero (sopra la
## scrivania il mobile stava in mezzo: Lethe arrivava dentro il PC e lo raggiungeva solo di sbieco).
const PAINTING_CELL := Vector2i(15, 0)
const PLANT_CELL := Vector2i(7, 2)
const PAINTING_ENTRY := "painting"

var prologue: Node
## La fine dell'atto 1 nella stanza (dopo il capitolo 1).
var epilogue: Node


func _ready() -> void:
	get_tree().paused = false                   # una scena nuova parte sempre in movimento
	hero.position = room.player_start()
	var entry := ""
	if not pending_save.is_empty():
		state.load_save(pending_save)
		entry = String(pending_save.get("entry", ""))
		var saved := GameState.saved_position(pending_save)
		if saved != Vector2.ZERO:                  # tornando dalla foresta non c'è posizione
			hero.global_position = saved
		pending_save = {}
	_after_chapter()
	# Magia e spada solo se Lethe le ha (all'inizio no). Si riguarda quando si chiude il menu:
	# lì si può cambiare l'arma.
	sync_abilities()
	pause_menu.closed.connect(sync_abilities)
	pause_menu.setup(state, hero, music)
	pause_menu.loaded.connect(resume_save)
	talk.setup(room, hero, state)
	if state.flag("chapter1_done"):              # il quadro (messo da qui): ci si parla
		talk.things.append({"id": "forest_painting", "rect": painting_rect()})
	# Bussano alla porta: i dialoghi sanno se c'è qualcuno (knocking) e possono rispondere.
	knock.setup(room)
	knock.is_busy = talk.is_talking
	talk.extra_states.append(knock)
	prologue = Prologue.new()
	prologue.name = "Prologue"
	add_child(prologue)
	prologue.setup(room, hero, talk, knock, state, music)
	prologue.finished.connect(_on_prologue_finished)
	var grey := WorldGrey.new()                 # le bugie spengono i colori
	add_child(grey)
	grey.setup(state)
	Music.play_loop(music)
	talk.extra_states.append(self)              # il quadro: told_truth(), enter_painting()
	if state.flag("chapter1_done"):
		epilogue = Epilogue.new()
		epilogue.name = "Epilogue"
		add_child(epilogue)
		epilogue.setup(self)
	if from_opening:
		from_opening = false
		prologue.wake_up()
	elif entry == "chapter_end":
		prologue.wake_up(1.0, "chapter1_wake")
	elif entry == PAINTING_ENTRY:
		hero.global_position = painting_front()


## Il prologo è finito: Lethe è caduta nello specchio, si va nella foresta (con lo stato).
func _on_prologue_finished() -> void:
	sync_abilities()
	state.place = "The Forest"
	pending_save = state.to_save(Vector2.ZERO, int(hero.get("sword_stage")))
	if is_inside_tree() and get_tree().current_scene == self:
		get_tree().change_scene_to_file(FOREST)


## Dopo il capitolo 1 la stanza è un po' cambiata: sulla parete il quadro della foresta (com'è
## andata: con la verità o con le bugie) e sulla pianta una foglia nuova. Il quadro è una cosa
## con cui si parla: porta nella foresta.
func _after_chapter() -> void:
	if not state.flag("chapter1_done"):
		return
	room.place(room.object_layer, "plant_leaf", PLANT_CELL)
	room.place(room.wall_layer, painting_tile(), PAINTING_CELL)


func painting_tile() -> String:
	return "forest_painting" if told_truth() else "forest_painting_lie"


## Il rettangolo del quadro (relativo alla stanza), per parlarci.
func painting_rect() -> Rect2:
	var size := float(room.data["tile"])
	return Rect2(Vector2(PAINTING_CELL) * size, Vector2(2, 2) * size)


## Dove sta Lethe arrivando dal quadro: sul pavimento, subito sotto, già davanti al quadro.
func painting_front() -> Vector2:
	return room.position + room.floor_layer.map_to_local(PAINTING_CELL + Vector2i(1, 2))


## Per i dialoghi: l'atto 1 è finito (dopo l'epilogo il quadro si apre).
func act_done() -> bool:
	return state.flag("act1_done")


## Per i dialoghi: il capitolo 1 è finito (la pianta, lo specchio, il quadro).
func chapter_done() -> bool:
	return state.flag("chapter1_done")


## Per i dialoghi: ha detto più verità che bugie.
func told_truth() -> bool:
	return int(state.truth) >= int(state.lies)


## Dai dialoghi (il quadro): dentro, nella foresta, davanti all'albero.
func enter_painting() -> void:
	hero.set(&"frozen", true)
	hero.set(&"scripted", true)
	var fade := RouteTransition.start(get_tree(), told_truth())   # la verità: dolce; le bugie: spirale
	create_tween().tween_property(music, "volume_db", -30.0, RouteTransition.LEAVE)
	await fade.leave()
	fade.arrive()
	state.place = "The Forest"
	var data := state.to_save(Vector2.ZERO, int(hero.get("sword_stage")))
	data["zone"] = "tree"
	data["entry"] = PAINTING_ENTRY
	pending_save = data
	if is_inside_tree() and get_tree().current_scene == self:
		get_tree().change_scene_to_file(Zones.scene("tree"))


## La scena del posto di un salvataggio (la stanza o la foresta).
static func scene_for_save(data: Dictionary) -> String:
	if String(data.get("place", "")) == "The Forest":
		return Zones.scene(String(data.get("zone", Zones.FIRST)))
	return ROOM


## Riprende un salvataggio da capo: la scena del suo posto si ricarica, così tornano anche
## le cose che non stanno nello stato del menu (i nemici sconfitti, lo specchio, gli eventi).
## Lo usano la stanza e la foresta quando si carica dal menu di pausa.
static func resume_save(data: Dictionary) -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.current_scene == null:
		return
	pending_save = data
	tree.change_scene_to_file.call_deferred(scene_for_save(data))


func sync_abilities() -> void:
	hero.can_cast = state.can_cast()
	hero.spell = state.spell
	hero.can_slash = state.can_slash()
	hero.sword_stage = state.sword_stage()     # la spada cresce con le bugie


func _process(delta: float) -> void:
	state.play_time += delta   # in pausa conta il menu
