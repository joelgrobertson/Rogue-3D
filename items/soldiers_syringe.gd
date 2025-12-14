extends Item
class_name SoldiersSyringe

# Risk of Rain 2 style - simple attack speed boost that stacks

func _init():
	item_name = "Soldier's Syringe"
	description = "Increases attack speed"
	rarity = "common"
	attack_speed_modifier = 1.15  # 15% per stack

# When picked up, if we already have this item, just increment stack
func on_pickup(player: Player):
	# Check if player already has this item
	for item in player.active_items:
		if item != self and item.get_script() == get_script():
			item.stack_count += 1
			# Update the modifier based on stacks
			item.attack_speed_modifier = 1.0 + (0.15 * item.stack_count)
			return
