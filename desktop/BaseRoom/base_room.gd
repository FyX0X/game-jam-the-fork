extends Node3D

class_name BaseRoom

signal room_cleared

# This allows you to choose which enemy scene to load for each room
@export var enemy_scene: PackedScene 
@export var enemy_count: int = 3

var game_manager: GameManager = null

func _ready():
	spawn_enemies()
	$Enemies.child_exiting_tree.connect(_on_enemy_removed)

func spawn_enemies():
	# Loop through the Marker3Ds we placed in the 
	var spawns = $Markers.get_children()
	for i in range(min(enemy_count, $Markers.get_child_count())):
		var marker = spawns[i]
		if enemy_scene:
			var enemy: BaseEnemy = enemy_scene.instantiate()
			enemy.game_manager = game_manager
			$Enemies.add_child(enemy)
			enemy.global_position = marker.global_position

func get_enemies() -> Array[BaseEnemy]:
	var list: Array[BaseEnemy] = []
	list.assign($Enemies.get_children())
	return list

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_enemy_removed(_node):
	print("_on_enemy_removed() called")
	# We use call_deferred to wait until the node is fully gone from the tree
	check_room_status.call_deferred()

func check_room_status():
	if $Enemies.get_child_count() == 0:
		print("check_room_status: Room EMPTY !!!")
		room_cleared.emit()
