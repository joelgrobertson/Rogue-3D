extends Item
class_name BrilliantBehemoth

# Legendary item: Melee attacks fire forward projectiles

@export var projectile_count: int = 3
@export var projectile_damage_percent: float = 0.6  # 60% of melee damage
@export var projectile_spread: float = 15.0  # degrees

var projectile_scene = preload("res://scenes/projectile.tscn")

func _init():
	item_name = "Brilliant Behemoth"
	description = "Melee attacks fire piercing projectiles forward"
	rarity = "legendary"
	damage_modifier = 1.25  # 25% damage boost
	attack_speed_modifier = 1.15  # 15% attack speed

func on_attack(player: Player, data: Dictionary = {}):
	# Fire projectiles in a spread pattern
	var base_damage = player.base_damage * player.damage_multiplier
	var projectile_damage = base_damage * projectile_damage_percent
	
	# Get camera forward direction
	var camera = player.get_node("Camera3D")
	var forward = -camera.global_transform.basis.z
	
	# Calculate spread
	var total_stacks = stack_count
	var actual_projectile_count = projectile_count + (total_stacks - 1)  # More projectiles per stack
	
	for i in range(actual_projectile_count):
		var projectile = projectile_scene.instantiate()
		player.get_parent().add_child(projectile)
		projectile.global_position = camera.global_position + forward * 0.5
		
		# Apply spread
		var spread_offset = (i - actual_projectile_count / 2.0) * projectile_spread
		var spread_basis = Basis(Vector3.UP, deg_to_rad(spread_offset))
		projectile.direction = spread_basis * forward
		
		projectile.damage = projectile_damage
		projectile.pierce_count = total_stacks  # Pierces more enemies with stacks
	
	print("Brilliant Behemoth: Fired ", actual_projectile_count, " projectiles!")

func on_pickup(player: Player):
	# First time pickup message
	if stack_count == 1:
		print("★ LEGENDARY ITEM ACQUIRED: ", item_name, " ★")
