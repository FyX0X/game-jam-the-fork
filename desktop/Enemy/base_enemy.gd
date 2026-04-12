extends CharacterBody3D
class_name BaseEnemy


@onready var health_bar = $HealthBarContainer/SubViewport/HealthBar

@export var enemy_name: String = "Base Enemy"
@export var max_health: int = 100
@export var resistance = Spell.Element.NEUTRAL
@export var weakness = Spell.Element.NEUTRAL
@export var damage: int = 10
var current_health: int

@export_group("Visuals")
@export var idle_texture: Texture2D
@export var attack_texture: Texture2D

var game_manager: GameManager = null

var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready():
	max_health *= Global.nb_joueurs
	current_health = max_health
	if idle_texture:
		$Sprite3D.texture = idle_texture
	$AnimationPlayer.play("idle")
	$AttackTimer.wait_time = randf() + 0.5
	$AttackTimer.start()
	
	health_bar.max_value = max_health
	health_bar.min_value = 0
	update_ui()

func _physics_process(delta):
	# All enemies use this basic gravity logic
	if not is_on_floor():
		velocity.y -= gravity * delta
	move_and_slide()

func take_damage(amount):
	current_health -= amount
	$AnimationPlayer.play("hurt")
	$AnimationPlayer.queue("idle")
	update_ui()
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
	# 1. Change to Attack Texture
	if attack_texture:
		$Sprite3D.texture = attack_texture
	
	# 2. Play the 'squish' or 'lunge' from your AnimationPlayer
	# $AnimationPlayer.play("attack_movement") 
	

	var target: Player = game_manager.get_random_player()
	target.take_damage(damage)
	
	#print("enemy: ", enemy_name, " attacks player")
	
	# 4. Create a quick timer to swap back to idle
	# 0.2 seconds is usually a good 'impact' duration
	if get_tree() == null:
		return
	await get_tree().create_timer(0.2).timeout
	
	# 5. Change back to Idle Texture
	if idle_texture:
		$Sprite3D.texture = idle_texture
		



func update_ui():
	health_bar.value = current_health
