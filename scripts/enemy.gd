extends CharacterBody3D
class_name Enemy

@export var max_health: float = 50.0
@export var move_speed: float = 3.0
@export var damage: float = 10.0
@export var attack_range: float = 2.0
@export var attack_cooldown: float = 1.5

var current_health: float
var player: Player = null
var can_attack: bool = true
var attack_timer: float = 0.0

func _ready():
	current_health = max_health
	# Find player
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta):
	if not player:
		return
	
	# Move towards player
	var direction = (player.global_position - global_position).normalized()
	direction.y = 0  # Keep on same vertical plane
	
	var distance = global_position.distance_to(player.global_position)
	
	if distance > attack_range:
		# Chase player
		velocity = direction * move_speed
		look_at(player.global_position)
	else:
		# In attack range
		velocity = Vector3.ZERO
		look_at(player.global_position)
		
		# Attack
		if can_attack:
			_attack_player()
	
	move_and_slide()
	
	# Handle attack cooldown
	if not can_attack:
		attack_timer += delta
		if attack_timer >= attack_cooldown:
			can_attack = true
			attack_timer = 0.0

func _attack_player():
	can_attack = false
	player.take_damage(damage)
	print("Enemy attacked player for ", damage, " damage")

func take_damage(amount: float):
	current_health -= amount
	print("Enemy took ", amount, " damage. HP: ", current_health, "/", max_health)
	
	# Visual feedback here (damage numbers, hit flash, etc)
	
	if current_health <= 0:
		die()

func die():
	print("Enemy died!")
	# Drop items, spawn particles, etc
	queue_free()
