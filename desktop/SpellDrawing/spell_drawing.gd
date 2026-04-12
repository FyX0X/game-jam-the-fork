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
	
	# Configuration de base
	trace.width = 10.0
	trace.begin_cap_mode = Line2D.LINE_CAP_ROUND 
	trace.end_cap_mode = Line2D.LINE_CAP_ROUND 
	trace.joint_mode = Line2D.LINE_JOINT_ROUND 
	
	# Création du dégradé sans passer par un fichier externe (plus sûr)
	var grad = Gradient.new()
	grad.set_color(0, Color(0.5, 0.8, 4.0)) # Bleu néon (HDR)
	grad.set_color(1, Color(1, 1, 1))       # Blanc
	trace.gradient = grad
	
	# Connexions 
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
		
	if is_first_point:
		first_raw_point = raw_position
		is_first_point = false
	
	var relative_movement = raw_position - first_raw_point
	var scale_factor = 0.5 
	
	var final_position = screen_center + (relative_movement * scale_factor)
	trace.add_point(final_position)

# LA FONCTION QUI ÉTAIT COUPÉE 
func _on_spell_ended(p_id: int) -> void:
	if p_id != target_player_id:
		return
		
	print("Joueur ", p_id, " : Dessin terminé ! Points : ", trace.get_point_count())
	
	await get_tree().create_timer(0.5).timeout
	
	trace.clear_points()
