
extends CharacterBody2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var health: HealthComponent = $HealthComponent
@onready var attack_area: Area2D = $AttackArea
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var health_bar: ProgressBar = $HealthBar   # ✅ DIRECT REFERENCE

@export var speed: float = 140.0
@export var detection_range: float = 600.0
@export var attack_range: float = 80.0
@export var attack_cooldown: float = 1.2
@export var knockback_force: float = 420.0

var player: CharacterBody2D = null
var can_attack: bool = true
var phase: int = 1


func _ready() -> void:
	# Boss is ghostlike for movement
	collision_shape.disabled = true

	# ✅ Initialize boss bar
	health_bar.max_value = health.max_health
	health_bar.value = health.health
	print("Boss HP initialized:", health.health)

	await get_tree().process_frame
	player = get_tree().get_first_node_in_group("player") as CharacterBody2D

	health.died.connect(_on_died)


func _physics_process(_delta: float) -> void:
	# ✅ Keep boss bar synced
	health_bar.value = health.health

	if player == null:
		player = get_tree().get_first_node_in_group("player") as CharacterBody2D
		velocity = Vector2.ZERO
		return

	var dist: float = global_position.distance_to(player.global_position)

	if dist > detection_range:
		velocity = Vector2.ZERO
		sprite.play("didle")
		move_and_slide()
		return

	if dist > attack_range:
		chase_player()
		move_and_slide()
		return

	velocity = Vector2.ZERO
	sprite.play("dattackside")
	try_attack()
	move_and_slide()


func chase_player() -> void:
	var dir: Vector2 = (player.global_position - global_position).normalized()
	var mult := get_phase_multiplier()
	velocity = dir * speed * mult
	sprite.flip_h = dir.x < 0
	sprite.play("dwalk")


func get_phase_multiplier() -> float:
	if phase == 1:
		return 1.0
	elif phase == 2:
		return 1.3
	return 1.6


func try_attack() -> void:
	if not can_attack:
		return

	can_attack = false
	await get_tree().create_timer(0.25).timeout

	for body in attack_area.get_overlapping_bodies():
		if body is CharacterBody2D and body.has_node("HealthComponent"):
			var hp: HealthComponent = body.get_node("HealthComponent")
			hp.take_damage(25, self)

			var knock_dir := (body.global_position - global_position).normalized()
			body.velocity += knock_dir * knockback_force

	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true


# ==================================================
# ✅ DEATH — BOSS DISAPPEARS HERE
# ==================================================
func _on_died() -> void:
	# Stop all processing
	set_physics_process(false)
	set_process(false)

	# Stop movement
	velocity = Vector2.ZERO

	# ✅ Remove boss from the scene
	queue_free()
