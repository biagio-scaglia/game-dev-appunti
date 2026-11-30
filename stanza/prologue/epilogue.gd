extends Node
## La fine dell'atto 1, nella stanza (main.gd lo monta quando il capitolo 1 è finito). Lethe si
## è risvegliata nel letto: Selene non c'è (è rimasta di là: la si chiama, non risponde), la
## stanza è la stessa ma un po' cambiata, e le cose dicono cose nuove (stanza.dialogue, i rami
## `flag("chapter1_done")`: diverse se ha detto più verità o più bugie).
## - L'obiettivo: guardare la stanza (LOOKS_NEEDED cose che sono cambiate).
## - Guardate abbastanza, bussano. La voce dietro la porta sa che stanotte qualcosa è successo.
## - Dopo: il cartello di fine atto. Si resta in camera; il quadro della foresta (main.gd) ora
##   si apre e riporta di là ("act1_done"). Prima di allora: "Not yet."
## Si ricorda: "epilogue_looked" (cosa ha guardato), "act1_knock_over", "act1_done".

signal act_ended

const ObjectiveBanner := preload("res://ui/objective_banner.gd")
const ScreenText := preload("res://ui/screen_text.gd")

## Le cose che dopo il capitolo hanno qualcosa di nuovo da dire.
const CHANGED := ["window", "wall_calendar", "wall_poster", "nightstand", "paper_balls", "food_tray",
	"bed", "desk_pc", "console", "shelf", "dead_plant", "covered_mirror"]
const LOOKS_NEEDED := 3
const GOAL_LOOK := "Something changed. Look around (%d/%d)"
const GOAL_DOOR := "Someone is at the door"
const ACT_TITLE := "END OF ACT 1"

var state: RefCounted
var talk: Node
var knock: Node2D
var main: Node
var objective: CanvasLayer
var pace := 1.0


func setup(main_node: Node) -> void:
	main = main_node
	state = main.state
	talk = main.talk
	knock = main.knock
	objective = ObjectiveBanner.new()
	add_child(objective)
	knock.knock_over = state.flag("act1_knock_over")   # il bussare di stanotte: non ancora
	knock.knocking = false
	knock.series = 0
	knock.set(&"_wait", 1.0e9)                         # non da solo: dopo che ha guardato
	talk.talk_finished.connect(_on_talk_finished)
	knock.ended.connect(_on_knock_ended)
	_update()


func looked() -> Array:
	var value = state.flags.get("epilogue_looked", [])
	return value if value is Array else []


func act_done() -> bool:
	return state.flag("act1_done")


func current_objective() -> String:
	if act_done() or state.flag("act1_knock_over"):
		return ""
	if knock.knocking:
		return GOAL_DOOR
	return GOAL_LOOK % [mini(looked().size(), LOOKS_NEEDED), LOOKS_NEEDED]


func _update() -> void:
	objective.show_text(current_objective())


func _on_talk_finished(id: String) -> void:
	if id in CHANGED and id not in looked():
		var list := looked().duplicate()
		list.append(id)
		state.flags["epilogue_looked"] = list
	if looked().size() >= LOOKS_NEEDED and not state.flag("act1_knock_over") and not knock.knocking:
		knock.hurry(4.0)
	_update()


func _process(_delta: float) -> void:
	if objective and not act_done():
		objective.show_text(current_objective())


## Chi bussava se n'è andato: un attimo di silenzio, poi il cartello di fine atto.
func _on_knock_ended(_answered: bool) -> void:
	state.set_flag("act1_knock_over")
	_update()
	await get_tree().create_timer(1.2 * pace).timeout
	await end_act()


## Il cartello: il nero, END OF ACT 1, una riga; poi si torna in camera, liberi.
func end_act() -> void:
	if act_done():
		return
	state.set_flag("act1_done")
	var hero: Node = main.hero
	hero.set(&"frozen", true)
	var black := ScreenText.black_layer(main, 90)
	var canvas := black.get_parent()
	var title := ScreenText.centered_line(canvas, ACT_TITLE, Color(0.9, 0.88, 0.96))
	var line := ScreenText.centered_line(canvas, "The forest is in the painting. It isn't going anywhere.",
		Color(0.6, 0.56, 0.72))
	line.position.y += 26
	var t := create_tween()
	t.tween_property(black, "color:a", 1.0, 1.4 * pace)
	t.tween_property(title, "modulate:a", 1.0, 0.8 * pace)
	t.tween_property(line, "modulate:a", 1.0, 0.8 * pace)
	t.tween_interval(2.6 * pace)
	t.tween_property(title, "modulate:a", 0.0, 0.8 * pace)
	t.parallel().tween_property(line, "modulate:a", 0.0, 0.8 * pace)
	t.tween_property(black, "color:a", 0.0, 1.4 * pace)
	await t.finished
	canvas.queue_free()
	hero.set(&"frozen", false)
	objective.show_text("")
	act_ended.emit()
