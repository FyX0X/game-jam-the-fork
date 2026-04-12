extends Node
class_name GestureRecognizer

signal spell_recognized(spell_name: String, accuracy_score: float)

# --- RECORDING MODE ---
@export_group("Training Mode")
@export var is_recording : bool = false
@export var spell_name_to_record : String = "Fireball"
# ----------------------

var _current_stroke_raw_p1 : Array[Vector3] = []
var _current_stroke_raw_p2 : Array[Vector3] = []
var _q_recognizer : QRecognizer

func _ready() -> void:
	_q_recognizer = QRecognizer.new()
	add_child(_q_recognizer)
	
	Detection.spell_started.connect(_on_spell_started)
	Detection.point_received.connect(_on_point_received)
	Detection.spell_ended.connect(_on_spell_ended)

func _on_spell_started(p_id) -> void:
	match p_id:
		1:
			_current_stroke_raw_p1.clear()
		2:
			_current_stroke_raw_p2.clear()

func _on_point_received(p_id: int, raw_position: Vector2) -> void:
	var point = Vector3(raw_position.x, raw_position.y, 0.0)
	match p_id:
		1: _current_stroke_raw_p1.append(point)
		2: _current_stroke_raw_p2.append(point)

func _on_spell_ended(p_id: int) -> void:
	# On récupère le bon tableau selon le joueur
	var stroke : Array[Vector3] = []
	if p_id == 1: stroke = _current_stroke_raw_p1
	elif p_id == 2: stroke = _current_stroke_raw_p2
	
	if stroke.size() < 10:
		print("❌ Stroke too short for player ", p_id)
		return
		
	_process_and_classify(p_id, stroke)

func _process_and_classify(p_id: int, stroke_data: Array[Vector3]) -> void:
	# On utilise stroke_data au lieu de l'ancienne variable générique
	var points_normalized = _resample(stroke_data, QRecognizer.SAMPLING_RES)
	points_normalized = _scale(points_normalized)
	points_normalized = _translate(points_normalized, _get_centroid(points_normalized))
	
	var points_int = _transform_to_integers(points_normalized)
	var custom_lut = _construct_lut(points_int)
	
	var candidate = Gesture.new()
	candidate.points = points_normalized
	candidate.points_int = points_int
	candidate.lut = custom_lut
	
	if is_recording:
		_save_new_template(candidate)
	else:
		var detected_spell = _q_recognizer.classify(candidate)
		if detected_spell != "":
			print("🔮 Player ", p_id, " casted: ", detected_spell)
			# On émet le signal avec l'ID du joueur
			spell_recognized.emit(p_id, detected_spell, 1.0)
		else:
			print("❓ Spell not recognized for player ", p_id)

# --- SAVE FUNCTION ---
func _save_new_template(gesture: Gesture) -> void:
	# 1. Le nom officiel du sort (pour le cerveau $Q)
	gesture.gesture_name = spell_name_to_record
	
	# 2. On génère un nom de fichier unique (Fireball_1.tres, Fireball_2.tres...)
	var base_path = "res://gesture_templates/" + spell_name_to_record
	var file_index = 1
	var file_path = base_path + "_" + str(file_index) + ".tres"
	
	# Tant qu'un fichier avec ce nom existe, on augmente le numéro !
	while FileAccess.file_exists(file_path):
		file_index += 1
		file_path = base_path + "_" + str(file_index) + ".tres"
	
	# 3. On sauvegarde sur le disque
	var err = ResourceSaver.save(gesture, file_path)
	
	if err == OK:
		print("✅ SUCCESS! Variation #", file_index, " for spell '", spell_name_to_record, "' saved at: ", file_path)
	else:
		print("❌ ERROR: Could not save the spell. Did you create the 'gesture_templates' folder?")

# ==========================================
# NORMALIZATION MATH (Keep these exactly as they were!)
# ==========================================
func _resample(points: Array[Vector3], n: int) -> Array[Vector3]:
	var new_points : Array[Vector3] = []
	new_points.resize(n)
	new_points[0] = points[0]
	var num_points : int = 1
	var path_len = 0.0
	for i in range(1, points.size()): path_len += points[i-1].distance_to(points[i])
	var interval_length : float = path_len / (n - 1)
	var d : float = 0.0
	for i in range(1, points.size()):
		var small_d : float = points[i-1].distance_to(points[i])
		if (d + small_d >= interval_length):
			var first_point : Vector3 = points[i-1]
			while (d + small_d >= interval_length) and (num_points < n):
				var t : float = min(max((interval_length - d) / small_d, 0.0), 1.0)
				if is_nan(t): t = 0.5
				var new_vec3 = first_point.lerp(points[i], t)
				new_points[num_points] = new_vec3
				num_points += 1
				small_d = d + small_d - interval_length
				d = 0.0
				first_point = new_points[num_points - 1]
			d = small_d
		else:
			d += small_d
	if num_points == n - 1: new_points[num_points] = points.back()
	return new_points

func _scale(points: Array[Vector3]) -> Array[Vector3]:
	var minx = INF; var miny = INF; var maxx = -INF; var maxy = -INF
	for p in points:
		minx = min(minx, p.x); miny = min(miny, p.y)
		maxx = max(maxx, p.x); maxy = max(maxy, p.y)
	var new_points : Array[Vector3] = []; new_points.resize(points.size())
	var scale_factor : float = max(maxx - minx, maxy - miny)
	if scale_factor == 0: scale_factor = 1.0
	for i in range(points.size()): new_points[i] = Vector3((points[i].x - minx) / scale_factor, (points[i].y - miny) / scale_factor, points[i].z)
	return new_points

func _translate(points: Array[Vector3], centroid: Vector3) -> Array[Vector3]:
	var new_points : Array[Vector3] = []; new_points.resize(points.size())
	for i in range(points.size()): new_points[i] = Vector3(points[i].x - centroid.x, points[i].y - centroid.y, points[i].z)
	return new_points

func _transform_to_integers(points: Array[Vector3]) -> Array[Vector3i]:
	var new_ints : Array[Vector3i] = []; new_ints.resize(points.size())
	for i in range(points.size()):
		new_ints[i].x = int((points[i].x + 1.0) / 2.0 * (QRecognizer.MAX_INT_COORDS - 1))
		new_ints[i].y = int((points[i].y + 1.0) / 2.0 * (QRecognizer.MAX_INT_COORDS - 1))
		new_ints[i].z = int(points[i].z)
	return new_ints

func _construct_lut(points_int: Array[Vector3i]) -> Dictionary:
	var lut = {}
	for i in range(QRecognizer.LUT_SIZE):
		for j in range(QRecognizer.LUT_SIZE):
			var min_dist : int = 999999
			var index_min : int = -1
			for t in range(points_int.size()):
				var row : int = points_int[t].y / QRecognizer.LUT_SCALE_FACTOR
				var col : int = points_int[t].x / QRecognizer.LUT_SCALE_FACTOR
				var dist : int = pow((row - i), 2) + pow((col - j), 2)
				if dist < min_dist:
					min_dist = dist
					index_min = t
			lut[Vector2(i, j)] = index_min
	return lut

func _get_centroid(points: Array[Vector3]) -> Vector3:
	var cx = 0.0; var cy = 0.0
	for p in points: cx += p.x; cy += p.y
	return Vector3(cx / points.size(), cy / points.size(), 0.0)
