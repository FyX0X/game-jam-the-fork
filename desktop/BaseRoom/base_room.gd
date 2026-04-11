extends Node3D

class_name BaseRoom

# This allows you to choose which enemy scene to load for each room
@export var enemy_scene: PackedScene 
@export var enemy_count: int = 3

func _ready():
	spawn_enemies()

func spawn_enemies():
	# Loop through the Marker3Ds we placed in the 
	var spawns = $Markers.get_children()
	for i in range(min(enemy_count, $Markers.get_child_count())):
		var marker = spawns[i]
		if enemy_scene:
			var enemy = enemy_scene.instantiate()
			$Enemies.add_child(enemy)
			enemy.global_position = marker.global_position

func get_enemies() -> Array[BaseEnemy]:
	var list: Array[BaseEnemy] = []
	list.assign($Enemies.get_children())
	return list

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
