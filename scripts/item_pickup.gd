extends Area3D
class_name ItemPickup

@export var item_resource: Item  # Assign an item resource in the editor
@export var rotate_speed: float = 90.0  # Degrees per second

@onready var mesh_instance: MeshInstance3D = $MeshInstance3D

func _ready():
	body_entered.connect(_on_body_entered)
	
	# Visual setup - you can replace with actual 3D models
	if not mesh_instance:
		mesh_instance = MeshInstance3D.new()
		add_child(mesh_instance)
		var sphere = SphereMesh.new()
		sphere.radius = 0.3
		mesh_instance.mesh = sphere
	
	# Color based on rarity
	if item_resource:
		var material = StandardMaterial3D.new()
		match item_resource.rarity:
			"common":
				material.albedo_color = Color.GRAY
			"uncommon":
				material.albedo_color = Color.GREEN
			"rare":
				material.albedo_color = Color.BLUE
			"legendary":
				material.albedo_color = Color.GOLD
		mesh_instance.material_override = material

func _process(delta):
	# Rotate for visual appeal
	rotate_y(deg_to_rad(rotate_speed * delta))
	
	# Bob up and down
	var bob = sin(Time.get_ticks_msec() / 500.0) * 0.1
	mesh_instance.position.y = bob

func _on_body_entered(body):
	if body is Player and item_resource:
		# Give item to player
		var item_instance = item_resource.duplicate()
		body.add_item(item_instance)
		
		# Visual/audio feedback
		print("Picked up: ", item_resource.item_name)
		
		# Destroy pickup
		queue_free()
