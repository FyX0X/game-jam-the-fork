extends CharacterBody3D
class_name BaseEnemy

@export var enemy_name: String = "Base Enemy"
@export var max_health: int = 100
@export var resistance = Spell.Element.NEUTRAL
@export var weakness = Spell.Element.NEUTRAL
@export var damage: int = 10
var current_health: int

var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready():
	current_health = max_health
	$AnimationPlayer.play("idle")
	$AttackTimer.wait_time = randf() + 0.5
	$AttackTimer.start()

func _physics_process(delta):
	# All enemies use this basic gravity logic
	if not is_on_floor():
		velocity.y -= gravity * delta
	move_and_slide()

func take_damage(amount):
	current_health -= amount
	$AnimationPlayer.play("hurt")
	$AnimationPlayer.queue("idle")
	if current_health <= 0:
		die()

func get_hit(spell: Spell):
	var damage = spell.damage
	if spell.element == resistance:
		damage /= 2 
	elif spell.element == weakness:
		damage *= 2
	take_damage(damage) 
	
func die():
	queue_free()


func _on_attack_timer_timeout() -> void:
	return 
	$AnimationPlayer.play("attack")
	var main_node = get_tree().root.find_child("Main", true, false)
	var target: Player = main_node.get_random_player()
	target.take_damage(damage)
	
	print("enemy: ", enemy_name, " attacks player")
