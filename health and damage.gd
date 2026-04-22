
extends Node
class_name HealthComponent

signal health_changed(current, max)
signal died
signal damaged(amount, source)

@export var max_health: int = 100
@export var can_take_damage: bool = true

var health: int
var owner_label: String = "UNKNOWN"


func _ready() -> void:
	health = max_health

	# ✅ Identify owner for debugging
	if get_parent().is_in_group("player"):
		owner_label = "PLAYER"
	else:
		owner_label = "ENEMY"

	print("🩸[" + owner_label + "] HealthComponent ready. HP:", health, "/", max_health)


func take_damage(amount: int, source = null) -> void:
	print("💥[" + owner_label + "] take_damage called with:", amount)

	if not can_take_damage:
		print("⛔[" + owner_label + "] Damage blocked: can_take_damage is false")
		return

	if amount <= 0:
		print("⛔[" + owner_label + "] Damage blocked: amount <= 0")
		return

	health -= amount
	health = clamp(health, 0, max_health)

	print("✅[" + owner_label + "] HP now:", health, "/", max_health)

	emit_signal("damaged", amount, source)
	emit_signal("health_changed", health, max_health)

	if health <= 0:
		die()


func heal(amount: int) -> void:
	if amount <= 0:
		return

	health += amount
	health = clamp(health, 0, max_health)

	print("💚[" + owner_label + "] Healed. HP:", health, "/", max_health)

	emit_signal("health_changed", health, max_health)


func die() -> void:
	print("☠ [" + owner_label + "] DIED")
	emit_signal("died")
