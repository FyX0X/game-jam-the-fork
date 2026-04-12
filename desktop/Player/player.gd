extends Node3D
class_name Player

signal stats_changed(hp: float, mp: float)

@export var spell_scene: PackedScene # Drag your Spell.tscn here in the Inspector
@export var max_health: float = 100
@export var health_regen: float = 1
@export var max_mana: float = 100
@export var mana_regen: float = 5
@export var player_id: int = 0
# Dans player.gd, avec les autres variables @export
# Liste ordonnée de vos textures (assurez-vous que les chemins sont corrects)
var wand_list: Array[Texture2D] = [
	preload("res://assets/images/wandSimple.png"),
	preload("res://assets/images/SphereWand.png"),
	preload("res://assets/images/FutureWand.png"),
	preload("res://assets/images/WandDOOM.png"),
	preload("res://assets/images/Baguette2.png"),
	preload("res://assets/images/SabreLaser.png"),
	preload("res://assets/images/StarWand.png"),
	preload("res://assets/images/DeathWand.png"),
	preload("res://assets/images/PainBaguette.png")
	
]

var current_wand_index: int = 0

var mana: float
var health: float
var alive: bool
var book_held: bool = false

var pos_modified_this_frame: bool = false


# This will store the reference to your Main script
var game_manager: GameManager = null
var hud: PlayerHUD = null

@onready var wand_hand: Node3D = $WandHand
@onready var wand: Sprite3D = $WandHand/Wand


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if Global.is_pvp_mode:
		max_health /= 5.0/2.0
	health = max_health
	mana = max_mana
	alive = true

	hide()
	stats_changed.emit(health, mana)
	Detection.change_skin.connect(_on_change_skin)

func _spell_action(spell: Spell):
	print("_spell_action connected.")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if !alive:
		return
	
	health = clampf(health + health_regen * delta, 0, max_health)
	mana = clampf(mana + mana_regen * delta, 0, max_mana)
	stats_changed.emit(health, mana)
	
	for level in range(1, 4):
		var input_map_cast_spell: String = "p{id}_cast_spell_{lvl}".format({"id": player_id, "lvl": level})
	
		if (Input.is_action_just_pressed(input_map_cast_spell)):
			var enemy: BaseEnemy = game_manager.get_front_enemy()
			cast_spell(enemy, Spell.Element.NEUTRAL, level)
	
	if (Input.is_action_just_pressed("hurt_player_debug")):
		take_damage(100)
	
	pos_modified_this_frame = false

func cast_spell(target: Node3D, type: Spell.Element, power_level: int):

	if book_held:
		print("book is held, cannot cast spell!")
		return

	var heal_sound = preload("res://assets/audio/Heal.wav")
	if !is_instance_valid(target):
		print("cast_spell: aborting target was null")
		return
	
	var spell: Spell = spell_scene.instantiate() as Spell
	
	# Setup BEFORE adding to tree
	spell.setup(type, power_level)
	if spell.element == Spell.Element.HOLY:
		print("ok", mana, 4*spell.mana_cost)
		if mana >= 3 * spell.mana_cost:
			$AudioStreamPlayer3D.stream = heal_sound
			$AudioStreamPlayer3D.play()
			mana -= spell.mana_cost * 3
			health += 50 + 40 * power_level
			spell.queue_free()
	# Check mana (the spell now knows its own cost based on level!)
	elif mana >= spell.mana_cost:
		mana -= spell.mana_cost
		get_tree().root.add_child(spell)
		spell.start_projectile(global_position, target)
	else:
		print("Insufficient Mana for Level ", power_level)
		spell.queue_free() # Clean up the unused instance

func take_damage(amount: float):
	health -= amount
	# $AnimationPlayer.play("hurt")
	if health <= 0:
		die()
		
func _on_change_skin(p_id: int) -> void:
	# On ignore le signal s'il ne s'adresse pas à ce joueur
	if p_id != player_id:
		return
		
	# On passe à l'index suivant
	current_wand_index = (current_wand_index + 1) % wand_list.size()
	
	# On applique la nouvelle texture au Sprite3D "Wand" 
	wand.texture = wand_list[current_wand_index]
	
	print("Joueur ", player_id, " - Nouvelle baguette équipée : ", wand_list[current_wand_index].resource_path.get_file())

func die():
	if !alive:
		return
	alive = false
	health = 0
	mana = 0
	stats_changed.emit(health, mana)
	if (book_held):
		toggle_small_book()
	hide()
	game_manager.on_player_death(player_id)

func toggle_small_book() -> void:
	if !alive:
		return
	book_held = !book_held
	hud.toggle_book_hud()
	$Book.position.y = 0 if book_held else -0.5
	$SpellDrawing.visible = !book_held

func move_wand(pos: Vector2) -> void:
	if !alive or pos_modified_this_frame:
		return
	pos_modified_this_frame = true
	pos.clampf(-256, 256)
	pos /= 256 * 4
	wand_hand.position = Vector3(pos.x, -pos.y, 0)
