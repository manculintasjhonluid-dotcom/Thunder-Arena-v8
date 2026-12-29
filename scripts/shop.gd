extends CanvasLayer
# The Healer's shop. Opens between waves, pauses the game, and lets the player spend coins.

const GameState = preload("res://scripts/game_state.gd")
const Sfx = preload("res://scripts/sfx.gd")

signal buy_requested(kind: String)
signal closed

const ITEMS := {
	"health": "Max Health  +20",
	"slam": "Slam Power  +8",
	"dash": "Quick Dash  -0.15s cooldown",
}

@onready var coins_label: Label = $Panel/CoinsLabel
@onready var greeting: Label = $Panel/Greeting
@onready var buttons := {
	"health": $Panel/HealthButton,
	"slam": $Panel/SlamButton,
	"dash": $Panel/DashButton,
}
@onready var close_button: Button = $Panel/CloseButton


func _ready() -> void:
	visible = false
	for kind in buttons:
		buttons[kind].pressed.connect(_on_buy.bind(kind))
	close_button.pressed.connect(close)


func open_shop(coins: int) -> void:
	greeting.text = "Welcome, Arguz! Spend your coins on something useful."
	visible = true
	get_tree().paused = true
	refresh(coins)
	close_button.grab_focus()
	Sfx.play_on(get_tree(), "click")


func refresh(coins: int) -> void:
	coins_label.text = "Coins: %d" % coins
	for kind in buttons:
		var lvl := GameState.upgrade_level(kind)
		var b: Button = buttons[kind]
		if lvl >= GameState.max_upgrade(kind):
			b.text = "%s   (Lv %d/%d)   MAX" % [ITEMS[kind], lvl, GameState.max_upgrade(kind)]
			b.disabled = true
		else:
			var c := GameState.cost(kind)
			b.text = "%s   (Lv %d/%d)   Cost: %d" % [ITEMS[kind], lvl, GameState.max_upgrade(kind), c]
			b.disabled = coins < c


func _on_buy(kind: String) -> void:
	buy_requested.emit(kind)


func close() -> void:
	visible = false
	get_tree().paused = false
	closed.emit()
