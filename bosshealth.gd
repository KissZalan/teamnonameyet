
extends CanvasLayer

@onready var bar: ProgressBar = $Control/HealthBar

var boss_health: HealthComponent

func attach_to_boss(health: HealthComponent) -> void:
	boss_health = health

	bar.max_value = health.max_health
	bar.value = health.max_health

	health.health_changed.connect(_on_health_changed)
	health.died.connect(_on_boss_died)

func _on_health_changed(current: int, max_health: int) -> void:
	bar.value = current

func _on_boss_died() -> void:
	queue_free()
