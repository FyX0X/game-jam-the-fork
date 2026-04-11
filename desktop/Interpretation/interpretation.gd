extends Node

signal spell_recognized(spell_name: String, accuracy_score: float)

var _current_stroke : Array[Vector2] = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# We listen to the same UDP signals as the drawing script!
	Detection.spell_started.connect(_on_spell_started)
	Detection.point_received.connect(_on_point_received)
	Detection.spell_ended.connect(_on_spell_ended)

func _on_spell_started() -> void:
	# Clear the previous gesture memory
	_current_stroke.clear()

func _on_point_received(raw_position: Vector2) -> void:
	# Store every point secretly while the player is drawing
	_current_stroke.append(raw_position)

func _on_spell_ended() -> void:
	# Security: If the player just tapped the screen, ignore it
	if _current_stroke.size() < 10:
		print("❌ Stroke too short to be a spell. Ignored.")
		return
	_analyze_gesture(_current_stroke)

_analyse_gesture(_current_stroke):
	return
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
