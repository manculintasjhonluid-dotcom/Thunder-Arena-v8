extends Control
# Story scenes told with the dialogue box. GameState.set_cutscene("intro") or ("ending") picks which one plays.

const GameState = preload("res://scripts/game_state.gd")
const DialogueBox = preload("res://scripts/dialogue_box.gd")
const InputSetup = preload("res://scripts/input_setup.gd")

@export_file("*.tscn") var arena_scene := "res://scenes/arena.tscn"
@export_file("*.tscn") var menu_scene := "res://scenes/main_menu.tscn"

var mode := "intro"
var ended := false
var portraits := {}
var actors := {}

@onready var background: TextureRect = $Background
@onready var dialogue = $Dialogue
@onready var fade: ColorRect = $Fade
@onready var end_card: Control = $EndCard
@onready var end_summary: Label = $EndCard/Summary
@onready var sfx = $Sfx


func _ready() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	InputSetup.ensure_actions()
	mode = GameState.get_cutscene()
	portraits = {
		"Gorm": DialogueBox.atlas("res://assets/sprites/processed/npc_green.png", Rect2(40, 45, 170, 170)),
		"Healer": DialogueBox.atlas("res://assets/sprites/processed/npc_blue.png", Rect2(110, 60, 260, 260)),
		"Arguz": DialogueBox.atlas("res://assets/sprites/processed/arguz_idle.png", Rect2(135, 222, 130, 130)),
	}
	actors = {"Gorm": $Gorm, "Healer": $Healer, "Arguz": $Arguz}
	var bg_path := "res://assets/backgrounds/level_1.png" if mode == "intro" else "res://assets/backgrounds/level_5.png"
	background.texture = load(bg_path)
	end_card.visible = false
	sfx.play_music("menu")
	dialogue.finished.connect(_on_finished)
	dialogue.line_started.connect(_on_line_started)
	fade.color.a = 1.0
	create_tween().tween_property(fade, "color:a", 0.0, 0.8)
	get_tree().create_timer(1.0).timeout.connect(_start)


func _line(who: String, text: String) -> Dictionary:
	return {"name": who, "text": text, "portrait": portraits[who]}


func _script() -> Array:
	if mode == "intro":
		return [
			_line("Gorm", "Arguz! Wake up! The Dread has reached the Lantern Market!"),
			_line("Arguz", "Then it's time. I am the last Thunder Smith. My hammer will end this."),
			_line("Healer", "I'll be right behind you. After every wave I'll patch you up. And I have a few things to sell, too."),
			_line("Gorm", "Five lands. Three waves each. And a Crimson Dread waiting at the very end."),
			_line("Arguz", "Then let's get started. For Voltara!"),
		]
	return [
		_line("Gorm", "It's... it's gone? The Crimson Dread is gone!"),
		_line("Healer", "The purple fog is lifting. Look, the stars are coming back."),
		_line("Arguz", "The Thunder Arena stands again. Voltara is safe."),
		_line("Gorm", "And that, dear listener, is how a hammer, a healer, and one very handsome green monster saved the kingdom."),
		_line("Healer", "Gorm, you didn't do anything."),
		_line("Gorm", "I narrated! That's the hardest part!"),
	]


func _start() -> void:
	dialogue.show_dialogue("", _script(), null)


func _on_line_started(who: String) -> void:
	for n in actors:
		var a: Node2D = actors[n]
		a.modulate = Color.WHITE if n == who else Color(0.5, 0.5, 0.58)
	if actors.has(who):
		var a: Node2D = actors[who]
		var home_y := a.position.y
		var tw := create_tween()
		tw.tween_property(a, "position:y", home_y - 10.0, 0.08)
		tw.tween_property(a, "position:y", home_y, 0.12)


func _on_finished() -> void:
	for n in actors:
		actors[n].modulate = Color.WHITE
	if mode == "intro":
		var tw := create_tween()
		tw.tween_property(fade, "color:a", 1.0, 0.7)
		tw.tween_callback(_go_to_arena)
	else:
		ended = true
		end_summary.text = "Coins collected: %d" % GameState.coins()
		if GameState.endless_unlocked():
			end_summary.text += "\nEndless Mode is now unlocked in the menu!"
		end_card.visible = true
		sfx.play("victory")


func _go_to_arena() -> void:
	GameState.set_position(0, 0)
	GameState.save()
	get_tree().change_scene_to_file(arena_scene)


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if ended and (key.keycode == KEY_ENTER or key.keycode == KEY_KP_ENTER):
		GameState.new_run()
		get_tree().change_scene_to_file(menu_scene)
