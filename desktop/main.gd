extends Node


@export var two_player_mode: bool = true
@onready var player1: Player = $Player1
@onready var player2: Player = $Player2
@onready var player_hud_container = $HUD/MarginContainer/HBoxContainer
@export var hud_scene: PackedScene # Drag PlayerHUD.tscn here
var active_players = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	active_players.clear()
	
	active_players.append(player1)
	player1.show()
	
	if (two_player_mode):
		active_players.append(player2)
		player2.show()
	
	setup_ui()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	


func setup_ui():
	# Loop through the active_players list we created earlier
	for p: Player in active_players:
		var hud = hud_scene.instantiate()
		player_hud_container.add_child(hud)
		hud.setup(p.player_id, p.max_health, p.max_mana)
		
		# Connect the player's signals to the HUD
		# This assumes your Player class has a 'stats_changed' signal
		p.stats_changed.connect(hud.update_ui)

func get_random_player() -> Player:
	if (active_players.is_empty()):
		return null
	return active_players.pick_random()
