extends Area3D
class_name Projectile

@export var speed: float = 20.0
@export var lifetime: float = 5.0
@export var damage: float = 10.0
@export var pierce_count: int = 0  # 0 = destroy on hit, >0 = pierce through enemies

var direction: Vector3 = Vector3.FORWARD
var enemies_hit: Array = []
var time_alive: float = 0.0

func _ready():
	body_entered.connect(_on_body_entered)

func _physics_process(delta):
	global_position += direction * speed * delta
	time_alive += delta
	
	if time_alive >= lifetime:
		queue_free()

func _on_body_entered(body):
	# Ignore the player who shot it
	if body is Player:
		return
	
	# Don't hit the same enemy twice
	if body in enemies_hit:
		return
	
	# Hit enemy
	if body.has_method("take_damage"):
		body.take_damage(damage)
		enemies_hit.append(body)
		
		# Destroy if can't pierce anymore
		if enemies_hit.size() > pierce_count:
			queue_free()
	
	# Hit wall/obstacle
	else:
		queue_free()
