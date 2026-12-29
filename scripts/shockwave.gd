extends Area2D
# A thunder wave that rolls along the floor after a heavy slam. Hurts villains once, smashes orbs.

const Fx = preload("res://scripts/fx.gd")

@export var speed := 560.0
@export var lifetime := 0.6
@export var damage := 18

var direction := 1
var age := 0.0
var spark_timer := 0.0
var hit: Array = []

@onready var visual: Node2D = $Visual


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	visual.scale.x = float(direction)


func _physics_process(delta: float) -> void:
	age += delta
	position.x += direction * speed * delta * (1.0 - 0.55 * age / lifetime)
	visual.modulate.a = clampf(1.0 - (age / lifetime) * (age / lifetime), 0.0, 1.0)
	spark_timer -= delta
	if spark_timer <= 0.0:
		spark_timer = 0.08
		Fx.puff(get_parent(), global_position + Vector2(0.0, -12.0), Color(0.4, 0.85, 1.0), 0.25)
	if age >= lifetime or position.x < -80.0 or position.x > 1232.0:
		queue_free()


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("villain") and body.has_method("take_damage") and not hit.has(body):
		hit.append(body)
		body.take_damage(damage, global_position.x - direction * 60.0)
		Fx.shake(get_tree(), 3.0, 0.12)


func _on_area_entered(area: Area2D) -> void:
	if area.has_method("destroy"):
		area.destroy()
