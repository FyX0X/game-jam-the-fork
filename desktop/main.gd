extends Node


@export var two_player_mode: bool = true
@onready var player1: Player = $Player1
@onready var player2: Player = $Player2

var active_players = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	active_players.clear()
	
	active_players.append(player1)
	player1.show()
	if (two_player_mode):
		active_players.append(player2)
		player2.show()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func get_random_player() -> Player:
	if (active_players.is_empty()):
		return null
	return active_players.pick_random()
