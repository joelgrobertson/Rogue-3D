extends Item
class_name FocusCrystal

# Synergy item: boosts damage when close to enemies, scales with magic damage

@export var close_range_threshold: float = 5.0  # meters
@export var damage_boost: float = 0.2  # 20% per stack when close

func _init():
	item_name = "Focus Crystal"
	description = "Deal bonus damage to nearby enemies"
	rarity = "rare"
	magic_damage_modifier = 1.1  # 10% magic damage

func on_attack(player: Player, data: Dictionary = {}):
	# This would ideally check distance to target before damage calculation
	# For now, we'll modify it in the on_hit event
	pass

func on_hit(player: Player, data: Dictionary):
	if not data.has("target"):
		return
	
	var target = data.get("target")
	var distance = player.global_position.distance_to(target.global_position)
	
	if distance <= close_range_threshold:
		# Apply bonus damage (in a real implementation, you'd modify before the hit)
		var bonus_damage = data.get("damage", 0) * damage_boost * stack_count
		if target.has_method("take_damage"):
			target.take_damage(bonus_damage)
		
		print("Focus Crystal bonus: +", bonus_damage, " damage (close range)")
