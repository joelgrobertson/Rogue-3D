extends CharacterBody3D
class_name Player

# Movement parameters
@export var base_move_speed: float = 7.0
@export var sprint_multiplier: float = 1.5
@export var jump_velocity: float = 6.0
@export var dash_speed: float = 15.0
@export var dash_duration: float = 0.2

# Combat parameters
@export var base_damage: float = 10.0
@export var base_attack_speed: float = 1.0  # attacks per second
@export var base_magic_damage: float = 15.0

# Look sensitivity
@export var mouse_sensitivity: float = 0.003

# Internal state
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")
var camera: Camera3D
var is_dashing: bool = false
var dash_time_remaining: float = 0.0
var dash_direction: Vector3 = Vector3.ZERO
var can_attack: bool = true
var attack_cooldown: float = 0.0

# Item-modified stats
var speed_multiplier: float = 1.0
var damage_multiplier: float = 1.0
var attack_speed_multiplier: float = 1.0
var magic_damage_multiplier: float = 1.0
var active_items: Array[Item] = []

# Nodes
@onready var weapon_raycast: RayCast3D = $Camera3D/WeaponRaycast
@onready var attack_timer: Timer = $AttackTimer

func _ready():
	camera = $Camera3D
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	# Setup attack timer
	attack_timer.one_shot = true
	attack_timer.timeout.connect(_on_attack_timer_timeout)

func _input(event):
	# Mouse look
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)

func _physics_process(delta):
	# Handle dash
	if is_dashing:
		_process_dash(delta)
		move_and_slide()
		return
	
	# Gravity
	if not is_on_floor():
		velocity.y -= gravity * delta
	
	# Jump
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
	
	# Dash
	if Input.is_action_just_pressed("dash") and can_dash():
		_start_dash()
	
	# Movement
	var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	var current_speed = base_move_speed * speed_multiplier
	if Input.is_action_pressed("sprint"):
		current_speed *= sprint_multiplier
	
	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)
	
	move_and_slide()
	
	# Combat
	if Input.is_action_just_pressed("attack_melee") and can_attack:
		_perform_melee_attack()
	
	if Input.is_action_just_pressed("attack_magic"):
		_perform_magic_attack()
	
	if Input.is_action_pressed("block"):
		_perform_block()

func _process_dash(delta):
	dash_time_remaining -= delta
	if dash_time_remaining <= 0:
		is_dashing = false
		velocity = Vector3.ZERO
	else:
		velocity = dash_direction * dash_speed

func _start_dash():
	var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	dash_direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	# Dash forward if no input
	if dash_direction == Vector3.ZERO:
		dash_direction = -transform.basis.z
	
	is_dashing = true
	dash_time_remaining = dash_duration
	
	# Trigger on_dash effects for items
	_trigger_item_event("on_dash")

func can_dash() -> bool:
	# Can add cooldown or stamina check here
	return not is_dashing

func _perform_melee_attack():
	can_attack = false
	var attack_delay = 1.0 / (base_attack_speed * attack_speed_multiplier)
	attack_timer.start(attack_delay)
	
	# Calculate final damage
	var final_damage = base_damage * damage_multiplier
	
	# Raycast for hit detection
	if weapon_raycast.is_colliding():
		var hit_object = weapon_raycast.get_collider()
		if hit_object.has_method("take_damage"):
			hit_object.take_damage(final_damage)
			
			# Trigger on_hit effects
			_trigger_item_event("on_hit", {"target": hit_object, "damage": final_damage})
	
	# Play attack animation/sound here
	_trigger_item_event("on_attack")

func _perform_magic_attack():
	var final_magic_damage = base_magic_damage * magic_damage_multiplier
	
	# Spawn projectile
	var projectile = preload("res://scenes/projectile.tscn").instantiate()
	projectile.direction = -camera.global_transform.basis.z  # Set BEFORE adding to tree
	projectile.damage = final_magic_damage
	
	# Spawn in front of camera, not inside player
	projectile.global_position = camera.global_position + projectile.direction * 1.5
	
	get_parent().add_child(projectile)
	
	_trigger_item_event("on_magic_cast", {"damage": final_magic_damage})

func _perform_block():
	# Blocking logic here
	_trigger_item_event("on_block")

func _on_attack_timer_timeout():
	can_attack = true

# ITEM SYSTEM
func add_item(item: Item):
	active_items.append(item)
	item.on_pickup(self)
	_recalculate_stats()

func remove_item(item: Item):
	active_items.erase(item)
	_recalculate_stats()

func _recalculate_stats():
	# Reset to base multipliers
	speed_multiplier = 1.0
	damage_multiplier = 1.0
	attack_speed_multiplier = 1.0
	magic_damage_multiplier = 1.0
	
	# Apply all item modifiers
	for item in active_items:
		speed_multiplier *= item.speed_modifier
		damage_multiplier *= item.damage_modifier
		attack_speed_multiplier *= item.attack_speed_modifier
		magic_damage_multiplier *= item.magic_damage_modifier

func _trigger_item_event(event_name: String, data: Dictionary = {}):
	for item in active_items:
		if item.has_method(event_name):
			item.call(event_name, self, data)

func take_damage(amount: float):
	# Trigger on_take_damage for items (for defensive items)
	var modified_damage = amount
	for item in active_items:
		if item.has_method("modify_incoming_damage"):
			modified_damage = item.modify_incoming_damage(modified_damage)
	
	# Apply damage to health here
	print("Player took ", modified_damage, " damage")
	_trigger_item_event("on_take_damage", {"damage": modified_damage})
