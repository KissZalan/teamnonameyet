
extends Area2D
class_name Hurtbox

@onready var health: HealthComponent = $"../HealthComponent"
@export var invulnerable := false

func _ready() -> void:
	area_entered.connect(_on_area_entered)

func _on_area_entered(area: Area2D) -> void:
	if invulnerable:
		return

	if area is Hitbox:
		health.take_damage(area.damage, area)
