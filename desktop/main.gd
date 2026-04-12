extends Node
class_name GameManager

@onready var player1: Player = $Player1
@onready var player2: Player = $Player2
@onready var player_hud_container = $HUD/MarginContainer/HBoxContainer
@export var hud_scene: PackedScene
@export var room_list: Array[PackedScene]
var active_players = []

var current_room_node: BaseRoom = null
var current_room_index: int = 0

var player_alive = Global.nb_joueurs

# Dictionary mapping spell name to its stats
var spell_data: Dictionary = {
	"Fireball": {
		"element": Spell.Element.FIRE,
		"level": 1
	},
	"StoneMissile": {
		"element": Spell.Element.ROCK,
		"level": 1
	},
	"Ice": {
		"element": Spell.Element.ICE,
		"level": 1
	},
	"Plant": {
		"element": Spell.Element.PLANTS,
		"level": 2
	},
	"Heal": {
		"element": Spell.Element.HOLY,
		"level": 1
	}
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Interpretation.spell_recognized.connect(process_spell_signal)
	Detection.toggle_book.connect(toggle_player_book_hud)
	Detection.point_received.connect(send_point_to_move_wand)
	# Give the players a direct link to this script
	player1.game_manager = self
	player2.game_manager = self

	active_players.clear()
	
	active_players.append(player1)
	player1.show()
	
	if Global.nb_joueurs == 2:
		active_players.append(player2)
		player2.show()
	else:
		player2.queue_free()
	
	setup_ui()
	
	if Global.is_pvp_mode == true:
		load_room(5)
	else:
		load_room(0)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if (Input.is_action_just_pressed("exit")):
		get_tree().quit()
	

func process_spell_signal(p_id: int, spell_name: String) -> void:
	if !spell_data.has(spell_name):
		return
	
	var player: Player = player1 if p_id == 1 else player2
	var target: Node3D
	
	if Global.is_pvp_mode:
		# En PvP, le joueur cible l'autre joueur
		target = player2 if p_id == 1 else player1
	else:
		# En PvE, on garde le comportement classique
		target = get_front_enemy()
	
	var spell_dict = spell_data[spell_name]
	player.cast_spell(target, spell_dict["element"], spell_dict["level"])
	

func setup_ui():
	# Loop through the active_players list we created earlier
	for p: Player in active_players:
		var hud = hud_scene.instantiate()
		player_hud_container.add_child(hud)
		hud.setup(p.player_id, p.max_health, p.max_mana)
		hud.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.stats_changed.connect(hud.update_ui)
		p.hud = hud

func load_room(index: int):
	# 1. Clean up the old room
	if current_room_node != null:
		current_room_node.queue_free()
	
	# 2. Instance the new room
	var new_room_resource = room_list[index]
	current_room_node = new_room_resource.instantiate() as BaseRoom
	current_room_node.game_manager = self
	
	# 3. Add it to the "World" slot
	$World.add_child(current_room_node)
	
	# 4. connect signal
	current_room_node.room_cleared.connect(_on_room_cleared)
	
	current_room_index = index
	
	print("Loaded Room: ", current_room_node.name)

func get_random_player() -> Player:
	if (active_players.is_empty()):
		return null
	return active_players.pick_random()

func get_front_enemy() -> BaseEnemy:
	var enemies: Array[BaseEnemy] = current_room_node.get_enemies()
	if enemies.is_empty():
		return null # Return nothing if everyone is dead
	return enemies[0]

func _on_room_cleared() -> void:
	print("Room cleared! Moving to next level...")
	for player in active_players:
		player.health += player.max_health * 0.25
	
	# Optional: Add a small delay so the player can see the last enemy explode
	await get_tree().create_timer(1.5).timeout
	
	# Load the next index in the list
	var next_index = current_room_index + 1
	if next_index == 5:
		get_tree().change_scene_to_file("res://EndMenu/win_menu.tscn")
		return
	
	if next_index < room_list.size():
		load_room(next_index)
		return
	print("_on_room_cleared: You Won.")
	get_tree().change_scene_to_file("res://EndMenu/win_menu.tscn")

func on_player_death(dead_player_id: int = 0):
	if Global.is_pvp_mode:
		var winner_id = 2 if dead_player_id == 1 else 1
		print("Fin du mode 1V1, le joueur ", winner_id, " a gagné !")
		# Rediriger vers un menu de victoire PvP spécifique si besoin
		get_tree().change_scene_to_file("res://EndMenu/win_menu.tscn") 
	else:
		# Logique PvE existante
		player_alive -= 1
		if player_alive <= 0:
			get_tree().change_scene_to_file("res://EndMenu/death_menu.tscn")
		

func toggle_player_book_hud(player_index: int) -> void:
	# Check if the player exists in the container
	var player: Player = player1 if player_index == 1 else player2
	if active_players.has(player):
		player.toggle_small_book()

func send_point_to_move_wand(player_index: int, pos: Vector2) -> void:
	var player: Player = player1 if player_index == 1 else player2
	if active_players.has(player):
		player.move_wand(pos)
