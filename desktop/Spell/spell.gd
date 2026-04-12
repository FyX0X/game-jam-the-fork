extends Node3D
class_name Spell

var element_sounds = {
	Element.FIRE: preload("res://assets/audio/Fireball.wav"),
	Element.ICE: preload("res://assets/audio/Freeze.wav"),
	Element.PLANTS: preload("res://assets/audio/ThornWhip.wav"),
	Element.HOLY: preload("res://assets/audio/Heal.wav"),
	Element.ROCK: preload("res://assets/audio/StoneMissile.wav"),
	Element.NEUTRAL: preload("res://assets/audio/SparkleSound.wav")
}
enum Element {
	NEUTRAL,
	FIRE,
	ICE,
	PLANTS,
	HOLY,
	ROCK
}

# Properties calculated at birth
var element: Element
var level: int
var damage: int
var mana_cost: int

@export var rotation_speed: float = 5
@onready var sprite = $Sprite3D

func _ready():
	pass

func _process(delta: float) -> void:
	$Sprite3D.rotate_z(delta * rotation_speed)
	
# This is our "Constructor"
func setup(p_element: Element, p_level: int):
	element = p_element
	level = p_level
	
	# --- SCALING LOGIC ---
	# Base damage 10, +10 per level
	damage = 25 + (level * 15)
	# Base cost 5, +5 per level
	mana_cost = 20 + (level * 10)
	
	# Apply visuals based on element (Textures or Colors)
	# (We use a call_deferred or check for 'is_node_ready' 
	# because setup might be called before the Sprite is in the tree)
	_apply_visuals()
	print("Spell: ", element, " initialized.")

func _apply_visuals():
	# Wait until the node is in the scene tree so @onready vars work
	if not is_node_ready(): await ready
	var explode_material = $ExplosionParticles.process_material as ParticleProcessMaterial
	
	if element_sounds.has(element):
		$AudioStreamPlayer3D.stream = element_sounds[element]
		
	match element:
		Element.FIRE: 
			sprite.modulate = Color.RED
			explode_material.color = Color.ORANGE_RED
		Element.ICE: 
			sprite.modulate = Color.BLUE
			explode_material.color = Color.BLUE
		Element.PLANTS: 
			sprite.modulate = Color.GREEN
			explode_material.color = Color.GREEN
		Element.HOLY: 
			sprite.modulate = Color.GOLD
			explode_material.color = Color.GOLD
		Element.ROCK: 
			sprite.modulate = Color.SADDLE_BROWN
			explode_material.color = Color.SADDLE_BROWN


func start_projectile(start_pos: Vector3, target_enemy: Node3D):
	global_position = start_pos
	
	# 3. Play sound (optional)
	$AudioStreamPlayer3D.play()
	
	# Create a smooth movement to the enemy
	var tween = create_tween()
	# Move to enemy position over 0.5 seconds
	tween.tween_property(self, "global_position", target_enemy.global_position + Vector3(0, 1.2, 0), 0.5)
	
	# When the movement finishes, hit the enemy and disappear
	tween.finished.connect(func():
# --- THE SAFETY CHECK ---
		if is_instance_valid(target_enemy):
			if target_enemy.has_method("get_hit"):
				# C'est un ennemi (comportement PvE classique)
				target_enemy.get_hit(self)
			elif target_enemy.has_method("take_damage"):
				# C'est un joueur (nouveau comportement PvP 1V1)
				target_enemy.take_damage(damage)
		else:
			print("Spell missed! Target was already destroyed.")
		explode() # Remove the spell from the world
	)


func explode():
	# 1. Hide the projectile sprite and trail so they don't look stuck
	$Sprite3D.hide()
	# $GPUParticles3D.emitting = false # Stop the trail
	
	# 2. Trigger the explosion visuals
	var explosion = $ExplosionParticles
	explosion.emitting = true
	

	
	
	# 4. Wait for the particles to finish before deleting the spell
	# This ensures the "smoke" doesn't vanish instantly
	await get_tree().create_timer(explosion.lifetime).timeout
	queue_free()
