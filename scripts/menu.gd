extends Control

const InputSetup = preload("res://scripts/input_setup.gd")
const GameState = preload("res://scripts/game_state.gd")
const DialogueBox = preload("res://scripts/dialogue_box.gd")

@export_file("*.tscn") var arena_scene := "res://scenes/arena.tscn"
@export_file("*.tscn") var cutscene_scene := "res://scenes/cutscene.tscn"

const STORY := [
	"Gather round, traveler. Gorm will tell you the tale of Arguz and the Dread.",
	"Long ago, the Thunder Arena stood proud at the heart of the kingdom of Voltara. Heroes came there to forge lightning into their hammers.",
	"Then a star fell from the sky, and a living shadow crawled out of it. The people called it the Dread.",
	"The Dread spreads like ink. Whatever it touches becomes its servant: purple Dreadlings, swift teal Skitters, and hulking orange Brutes.",
	"It took the Lantern Market first. Then the Drowned Swamp, the Ember Cliffs, and the Crystal Caverns.",
	"Now only one hero is left: Arguz, the last Thunder Smith, with his storm hammer. And a green monster who talks too much. That's me!",
	"At the end of the road waits the Crimson Dread, a monster that has swallowed the old Arena itself.",
	"Five lands. Three waves each. One hammer. Will you stop the Dread? The legend is yours to write!",
]

const HOW_TO_PLAY := [
	"Hey, challenger! Name's Gorm. Let me show you how this works.",
	"Move with A and D, or the arrow keys. Hold Shift to run, and press Space to jump.",
	"Press J for a quick swing. Tap it again and again for a 3-hit combo!",
	"Press K for the heavy hammer slam. It sends a thunder wave along the ground, too!",
	"Press L to dash. For a split second, nothing can hurt you. It needs a moment to recharge.",
	"Villains throw purple orbs. Jump over them, dash through them, or smash them with your hammer!",
	"Careful: in later levels, villains EVOLVE if they live too long, and two villains can FUSE into one stronger villain. Break them up!",
	"Beat three waves to clear a level, then visit the Healer's shop. Spend your coins on health, slam power or a faster dash.",
	"Five levels and a boss at the very end. Clear a level and it unlocks in LEVEL SELECT. Beat them all, and ENDLESS MODE opens. If you fall, Continue picks up where you left off!",
]

const MENU_TIPS := [
	"Psst! Pick STORY and I'll tell you the legend.",
	"Dash through an orb and it can't touch you!",
	"J, J, J: three quick swings make a combo.",
	"The Healer sells upgrades between waves. Save your coins!",
	"Your slam sends a thunder wave along the ground.",
	"Watch out for the boss at the end...",
	"Clear every level to unlock ENDLESS MODE!",
]

var tip_index := 0
var last_button: Button

@onready var buttons: VBoxContainer = $Buttons
@onready var continue_button: Button = $Buttons/ContinueButton
@onready var new_game_button: Button = $Buttons/NewGameButton
@onready var level_select_button: Button = $Buttons/LevelSelectButton
@onready var endless_button: Button = $Buttons/EndlessButton
@onready var story_button: Button = $Buttons/StoryButton
@onready var level_panel: Panel = $LevelPanel
@onready var level_buttons: Array = [$LevelPanel/Level0, $LevelPanel/Level1, $LevelPanel/Level2, $LevelPanel/Level3, $LevelPanel/Level4]
@onready var level_back_button: Button = $LevelPanel/LevelBackButton
@onready var how_button: Button = $Buttons/HowToPlayButton
@onready var options_button: Button = $Buttons/OptionsButton
@onready var quit_button: Button = $Buttons/QuitButton
@onready var options_panel: Panel = $OptionsPanel
@onready var fullscreen_check: CheckButton = $OptionsPanel/FullscreenCheck
@onready var volume_slider: HSlider = $OptionsPanel/VolumeSlider
@onready var back_button: Button = $OptionsPanel/BackButton
@onready var guide: Node2D = $Guide
@onready var dialogue = $Dialogue
@onready var tip_timer: Timer = $TipTimer
@onready var sfx = $Sfx


func _ready() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	InputSetup.ensure_actions()
	sfx.play_music("menu")
	options_panel.visible = false
	level_panel.visible = false
	_refresh_endless_button()
	continue_button.disabled = not GameState.has_save()
	continue_button.pressed.connect(_on_continue)
	new_game_button.pressed.connect(_on_new_game)
	story_button.pressed.connect(_on_story)
	level_select_button.pressed.connect(_on_level_select)
	endless_button.pressed.connect(_on_endless)
	level_back_button.pressed.connect(_on_level_back)
	for i in level_buttons.size():
		var lb: Button = level_buttons[i]
		lb.pressed.connect(_on_level_chosen.bind(i))
		lb.pressed.connect(_on_click_sound)
		lb.focus_entered.connect(_on_focus_sound)
		lb.mouse_entered.connect(_hover.bind(lb))
	level_back_button.pressed.connect(_on_click_sound)
	level_back_button.focus_entered.connect(_on_focus_sound)
	how_button.pressed.connect(_on_how_to_play)
	options_button.pressed.connect(_on_options)
	quit_button.pressed.connect(get_tree().quit)
	back_button.pressed.connect(_on_back)
	fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	volume_slider.value_changed.connect(_on_volume_changed)
	for b in buttons.get_children():
		if b is Button:
			b.mouse_entered.connect(_hover.bind(b))
			b.focus_entered.connect(_on_focus_sound)
			b.pressed.connect(_on_click_sound)
	dialogue.finished.connect(_on_dialogue_finished)
	tip_timer.timeout.connect(_on_tip_timer)
	_focus_first()
	get_tree().create_timer(0.8).timeout.connect(_first_tip)


func _focus_first() -> void:
	if not continue_button.disabled:
		continue_button.grab_focus()
	else:
		new_game_button.grab_focus()


func _on_focus_sound() -> void:
	sfx.play("hover", -4.0, 0.0)


func _on_click_sound() -> void:
	sfx.play("click")


func _hover(b: Button) -> void:
	if not b.disabled:
		b.grab_focus()


func _first_tip() -> void:
	guide.say(MENU_TIPS[0], 4.5)


func _on_tip_timer() -> void:
	if dialogue.is_open() or options_panel.visible:
		return
	tip_index = (tip_index + 1) % MENU_TIPS.size()
	guide.say(MENU_TIPS[tip_index], 4.5)


func _on_continue() -> void:
	if GameState.load_saved():
		get_tree().change_scene_to_file(arena_scene)


func _on_new_game() -> void:
	GameState.clear_save()
	GameState.new_run()
	GameState.set_cutscene("intro")
	get_tree().change_scene_to_file(cutscene_scene)


func _refresh_endless_button() -> void:
	if GameState.endless_unlocked():
		var best := GameState.best_endless()
		endless_button.text = "ENDLESS MODE" + ("   (Best: %d)" % best if best > 0 else "")
		endless_button.disabled = false
	else:
		endless_button.text = "ENDLESS MODE   (clear all levels)"
		endless_button.disabled = true


func _on_endless() -> void:
	GameState.start_endless()
	get_tree().change_scene_to_file(arena_scene)


func _on_level_select() -> void:
	buttons.visible = false
	level_panel.visible = true
	var unlocked := GameState.unlocked_levels()
	for i in level_buttons.size():
		var b: Button = level_buttons[i]
		if i <= unlocked:
			b.text = "%d.  %s" % [i + 1, GameState.LEVEL_NAMES[i]]
			b.disabled = false
		else:
			b.text = "%d.  LOCKED" % (i + 1)
			b.disabled = true
	level_buttons[0].grab_focus()


func _on_level_chosen(i: int) -> void:
	GameState.start_level(i)
	get_tree().change_scene_to_file(arena_scene)


func _on_level_back() -> void:
	level_panel.visible = false
	buttons.visible = true
	level_select_button.grab_focus()


func _gorm_portrait() -> Texture2D:
	return DialogueBox.atlas("res://assets/sprites/processed/npc_green.png", Rect2(40, 45, 170, 170))


func _on_story() -> void:
	buttons.visible = false
	last_button = story_button
	dialogue.show_dialogue("Gorm", STORY, _gorm_portrait())


func _on_how_to_play() -> void:
	buttons.visible = false
	last_button = how_button
	dialogue.show_dialogue("Gorm", HOW_TO_PLAY, _gorm_portrait())


func _on_dialogue_finished() -> void:
	buttons.visible = true
	last_button.grab_focus()


func _on_options() -> void:
	buttons.visible = false
	options_panel.visible = true
	fullscreen_check.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	volume_slider.value = db_to_linear(AudioServer.get_bus_volume_db(0))
	back_button.grab_focus()


func _on_back() -> void:
	options_panel.visible = false
	buttons.visible = true
	options_button.grab_focus()


func _on_fullscreen_toggled(on: bool) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)


func _on_volume_changed(v: float) -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(v, 0.0001)))
