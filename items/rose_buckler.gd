extends Item
class_name RoseBuckler

# Heal when you dash - encourages aggressive play

@export var heal_amount: float = 5.0

func _init():
	item_name = "Rose Buckler"
	description = "Dashing heals you"
	rarity = "common"
	speed_modifier = 1.1  # 10% movement speed bonus

func on_dash(player: Player, data: Dictionary = {}):
	var total_heal = heal_amount * stack_count
	
	# You'll implement actual healing in your player script
	if player.has_method("heal"):
		player.heal(total_heal)
	
	print("Healed for ", total_heal, " HP from dash!")
