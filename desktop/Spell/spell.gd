extends Node3D
class_name Spell

enum Element {
	NEUTRAL,
	FIRE,
	WATER,
	PLANTS,
	HOLY
}

# Properties calculated at birth
var element: Element
var level: int
var damage: int
var mana_cost: int

@onready var sprite = $Sprite3D

func _ready():
	pass
	
# This is our "Constructor"
func setup(p_element: Element, p_level: int):
	element = p_element
	level = p_level
	
	# --- SCALING LOGIC ---
	# Base damage 10, +10 per level
	damage = 10 + (level * 10)
	# Base cost 5, +5 per level
	mana_cost = 5 + (level * 5)
	
	# Apply visuals based on element (Textures or Colors)
	# (We use a call_deferred or check for 'is_node_ready' 
	# because setup might be called before the Sprite is in the tree)
	_apply_visuals()
	print("Spell: ", element, " initialized.")

func _apply_visuals():
	# Wait until the node is in the scene tree so @onready vars work
	if not is_node_ready(): await ready
	
	match element:
		Element.FIRE: sprite.modulate = Color.RED
		Element.WATER: sprite.modulate = Color.BLUE
		Element.PLANTS: sprite.modulate = Color.GREEN
		Element.HOLY: sprite.modulate = Color.GOLD


func start_projectile(start_pos: Vector3, target_enemy: BaseEnemy):
	global_position = start_pos
	
	# Create a smooth movement to the enemy
	var tween = create_tween()
	# Move to enemy position over 0.5 seconds
	tween.tween_property(self, "global_position", target_enemy.global_position, 0.5)
	
	# When the movement finishes, hit the enemy and disappear
	tween.finished.connect(func():
# --- THE SAFETY CHECK ---
		if is_instance_valid(target_enemy):
			target_enemy.get_hit(self)
		else:
			print("Spell missed! Target was already destroyed.")
		queue_free() # Remove the spell from the world
	)
