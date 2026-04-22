extends Node
class_name DamageSource

@export var damage: int = 25

func deal_damage(target):
	var health = target.get_node_or_null("HealthComponent")
	
	if health:
		health.take_damage(damage, self)
