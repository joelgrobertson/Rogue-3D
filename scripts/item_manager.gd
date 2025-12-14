extends Node
class_name ItemManager

# Define item pools by rarity
var common_items: Array[Item] = []
var uncommon_items: Array[Item] = []
var rare_items: Array[Item] = []
var legendary_items: Array[Item] = []

# Rarity weights (adjust for balance)
@export var common_weight: float = 70.0
@export var uncommon_weight: float = 20.0
@export var rare_weight: float = 8.0
@export var legendary_weight: float = 2.0

var item_pickup_scene = preload("res://scenes/item_pickup.tscn")

func _ready():
	_initialize_item_pools()

func _initialize_item_pools():
	# Register all your items here
	# Common items
	common_items.append(load("res://items/soldiers_syringe.gd").new())
	common_items.append(load("res://items/rose_buckler.gd").new())
	
	# Uncommon items
	uncommon_items.append(load("res://items/will_o_wisp.gd").new())
	
	# Rare items
	rare_items.append(load("res://items/focus_crystal.gd").new())
	
	# Legendary items
	legendary_items.append(load("res://items/brilliant_behemoth.gd").new())

func get_random_item() -> Item:
	var rarity = _roll_rarity()
	var pool: Array[Item] = []
	
	match rarity:
		"common":
			pool = common_items
		"uncommon":
			pool = uncommon_items
		"rare":
			pool = rare_items
		"legendary":
			pool = legendary_items
	
	if pool.is_empty():
		return null
	
	var random_item = pool[randi() % pool.size()]
	return random_item.duplicate()

func _roll_rarity() -> String:
	var total_weight = common_weight + uncommon_weight + rare_weight + legendary_weight
	var roll = randf() * total_weight
	
	if roll < legendary_weight:
		return "legendary"
	elif roll < legendary_weight + rare_weight:
		return "rare"
	elif roll < legendary_weight + rare_weight + uncommon_weight:
		return "uncommon"
	else:
		return "common"

func spawn_item_pickup(position: Vector3) -> ItemPickup:
	var pickup = item_pickup_scene.instantiate()
	pickup.item_resource = get_random_item()
	pickup.global_position = position
	return pickup

func spawn_specific_item(item: Item, position: Vector3) -> ItemPickup:
	var pickup = item_pickup_scene.instantiate()
	pickup.item_resource = item
	pickup.global_position = position
	return pickup

# Call this after defeating enemies or clearing rooms
func spawn_reward_items(position: Vector3, count: int = 3):
	for i in range(count):
		var offset = Vector3(randf_range(-2, 2), 0, randf_range(-2, 2))
		var pickup = spawn_item_pickup(position + offset)
		get_tree().current_scene.add_child(pickup)
