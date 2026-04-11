extends CharacterBody3D
class_name BaseEnemy

@export var enemy_name: String = "Base Enemy"
@export var max_health: int = 100
var current_health: int

var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready():
	current_health = max_health
	$AnimationPlayer.play("idle")

func _physics_process(delta):
	# All enemies use this basic gravity logic
	if not is_on_floor():
		velocity.y -= gravity * delta
	move_and_slide()

func take_damage(amount):
	current_health -= amount
	$AnimationPlayer.play("Hurt")
	if current_health <= 0:
		die()

func die():
	queue_free()
