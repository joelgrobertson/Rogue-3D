extends Resource
class_name Item

# Basic item info
@export var item_name: String = "Unknown Item"
@export var description: String = ""
@export var icon: Texture2D
@export var rarity: String = "common"  # common, uncommon, rare, legendary

# Stat modifiers (multiplicative)
@export var speed_modifier: float = 1.0
@export var damage_modifier: float = 1.0
@export var attack_speed_modifier: float = 1.0
@export var magic_damage_modifier: float = 1.0

# Stack count (for items that stack)
var stack_count: int = 1

# Called when the item is picked up
func on_pickup(player: Player):
	pass

# Called when player performs a melee attack
func on_attack(player: Player, data: Dictionary = {}):
	pass

# Called when player successfully hits an enemy
func on_hit(player: Player, data: Dictionary):
	pass

# Called when player casts magic
func on_magic_cast(player: Player, data: Dictionary):
	pass

# Called when player dashes
func on_dash(player: Player, data: Dictionary = {}):
	pass

# Called when player blocks
func on_block(player: Player, data: Dictionary = {}):
	pass

# Called when player takes damage
func on_take_damage(player: Player, data: Dictionary):
	pass

# Modify incoming damage (for defensive items)
func modify_incoming_damage(damage: float) -> float:
	return damage

func get_description_with_stats() -> String:
	var stats_text = description + "\n\n"
	
	if speed_modifier != 1.0:
		var percent = (speed_modifier - 1.0) * 100
		stats_text += "Speed: %+.0f%%\n" % percent
	
	if damage_modifier != 1.0:
		var percent = (damage_modifier - 1.0) * 100
		stats_text += "Damage: %+.0f%%\n" % percent
	
	if attack_speed_modifier != 1.0:
		var percent = (attack_speed_modifier - 1.0) * 100
		stats_text += "Attack Speed: %+.0f%%\n" % percent
	
	if magic_damage_modifier != 1.0:
		var percent = (magic_damage_modifier - 1.0) * 100
		stats_text += "Magic Damage: %+.0f%%\n" % percent
	
	if stack_count > 1:
		stats_text += "\nStacks: %d" % stack_count
	
	return stats_text
