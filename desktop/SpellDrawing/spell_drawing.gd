extends Node2D

@onready var trace = $Trace 
@onready var target_player_id : int = owner.player_id

# Variables
var screen_center : Vector2
var first_raw_point : Vector2 = Vector2.ZERO
var is_first_point : bool = true

func _ready() -> void:
	screen_center = Vector2(256, 256) 
	trace.clear_points()
	
	# --- SIGNALS CONNECTION ---
	Detection.spell_started.connect(_on_spell_started)
	Detection.point_received.connect(_on_point_received)
	Detection.spell_ended.connect(_on_spell_ended)

# --- DRAWING FUNCTIONS ---

func _on_spell_started(p_id: int) -> void:
	if p_id != target_player_id:
		return
		
	trace.clear_points()
	is_first_point = true

func _on_point_received(p_id: int, raw_position: Vector2) -> void:
	if p_id != target_player_id:
		return
		
	# Si c'est le premier point, on le stocke pour calculer le mouvement relatif
	if is_first_point:
		first_raw_point = raw_position
		is_first_point = false
	
	var relative_movement = raw_position - first_raw_point
	var scale_factor = 0.5 # Augmenté pour une meilleure visibilité
	
	var final_position = screen_center + (relative_movement * scale_factor)
	
	trace.add_point(final_position)

func _on_spell_ended(p_id: int) -> void:
	if p_id != target_player_id:
		return
		
	print("Joueur ", p_id, " : Dessin terminé ! Points : ", trace.get_point_count())
