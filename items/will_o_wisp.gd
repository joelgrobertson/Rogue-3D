extends Item
class_name WillOWisp

# On-hit effect: chance to explode and deal AOE damage

@export var explosion_chance: float = 0.1  # 10% base chance
@export var explosion_radius: float = 5.0
@export var explosion_damage_percent: float = 3.0  # 300% of base damage

var explosion_scene = preload("res://effects/explosion.tscn")  # You'll create this

func _init():
	item_name = "Will-o'-the-wisp"
	description = "Attacks have a chance to explode on hit"
	rarity = "uncommon"
	damage_modifier = 1.05  # Small damage boost too

func on_hit(player: Player, data: Dictionary):
	# Stack increases chance
	var actual_chance = explosion_chance * stack_count
	
	if randf() < actual_chance:
		_trigger_explosion(player, data)

func _trigger_explosion(player: Player, data: Dictionary):
	if not data.has("target"):
		return
	
	var target = data.get("target")
	var explosion_damage = data.get("damage", 0) * explosion_damage_percent
	
	# Create explosion effect
	if explosion_scene:
		var explosion = explosion_scene.instantiate()
		player.get_parent().add_child(explosion)
		explosion.global_position = target.global_position
	
	# Deal AOE damage
	var space_state = player.get_world_3d().direct_space_state
	var query = PhysicsShapeQueryParameters3D.new()
	var sphere = SphereShape3D.new()
	sphere.radius = explosion_radius
	query.shape = sphere
	query.transform = Transform3D(Basis(), target.global_position)
	
	var results = space_state.intersect_shape(query)
	for result in results:
		var body = result["collider"]
		if body != player and body.has_method("take_damage"):
			body.take_damage(explosion_damage)
	
	print("EXPLOSION! Dealt ", explosion_damage, " damage in ", explosion_radius, "m radius")
