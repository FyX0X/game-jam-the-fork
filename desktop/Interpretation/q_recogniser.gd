extends Node
class_name QRecognizer

const SAMPLING_RES : int = 64
const MAX_INT_COORDS : int = 1024
const LUT_SIZE : int = 64
const LUT_SCALE_FACTOR : int = MAX_INT_COORDS / LUT_SIZE
@export var tolerance_maximum : float = 7500000.0

@export var early_abandoning : bool = true
@export var lower_bounding : bool = true
@export var gesture_set : Array[Gesture] = []

signal classified_gesture(gesture_name : StringName)

func _init() -> void:
	# Load all saved spells from the templates folder
	var dir = DirAccess.open("res://gesture_templates")
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if file_name.ends_with(".tres") or file_name.ends_with(".res"):
				var resource_path = "res://gesture_templates/" + file_name
				var loaded_gesture = ResourceLoader.load(resource_path)
				if loaded_gesture is Gesture:
					gesture_set.append(loaded_gesture)
			file_name = dir.get_next()

func classify(candidate : Gesture) -> StringName:
	if gesture_set.is_empty():
		push_warning("QRecognizer: No gesture templates found!")
		return ""
		
	var min_distance : float = INF
	var recognized_class : StringName = ""
	
	# 1. On cherche le modèle qui ressemble le plus
	for template in gesture_set:
		var dist : float = greedy_cloud_match(candidate, template, min_distance)
		if dist < min_distance:
			min_distance = dist
			recognized_class = template.gesture_name
			
	# 2. LE BOUCLIER DE SÉCURITÉ
	print("📏 Distance mathématique calculée : ", min_distance)
	
	if min_distance > tolerance_maximum:
		print("❌ Trop brouillon ! La distance (", min_distance, ") dépasse la tolérance.")
		return "" # On renvoie du vide, le sort a échoué
		
	# Si on arrive ici, c'est que le sort est valide !
	classified_gesture.emit(recognized_class)
	return recognized_class

func greedy_cloud_match(gesture_1 : Gesture, gesture_2 : Gesture, min_so_far : float) -> float:
	var n : int = gesture_1.points_int.size()
	var eps : float = 0.5 
	var step : int = floor(pow(n, 1.0 - eps))
	
	if lower_bounding:
		var lb1 : Array[float] = compute_lower_bound(gesture_1, gesture_2, gesture_2.lut, step)
		var lb2 : Array[float] = compute_lower_bound(gesture_2, gesture_1, gesture_1.lut, step)
		
		var index_lb : int = 0
		for i in range(0, n, step):
			if lb1[index_lb] < min_so_far:
				min_so_far = min(min_so_far, cloud_distance(gesture_1.points_int, gesture_2.points_int, i, min_so_far))
			if lb2[index_lb] < min_so_far:
				min_so_far = min(min_so_far, cloud_distance(gesture_2.points_int, gesture_1.points_int, i, min_so_far))
			index_lb += 1
	else:
		for i in range(0, n, step):
			min_so_far = min(min_so_far, cloud_distance(gesture_1.points_int, gesture_2.points_int, i, min_so_far))
			min_so_far = min(min_so_far, cloud_distance(gesture_2.points_int, gesture_1.points_int, i, min_so_far))
			
	return min_so_far

func compute_lower_bound(gesture_1 : Gesture, gesture_2 : Gesture, target_lut : Dictionary, step : int) -> Array[float]:
	var n : int = gesture_1.points.size()
	var lb : Array[float] = []
	lb.resize(n / step + 1)
	var sat : Array[float] = []
	sat.resize(n)
	
	lb[0] = 0.0
	
	for i in range(0, n):
		var grid_x = int(gesture_1.points_int[i].x / LUT_SCALE_FACTOR)
		var grid_y = int(gesture_1.points_int[i].y / LUT_SCALE_FACTOR)
		var index : int = target_lut.get(Vector2(grid_x, grid_y), 0) # Fallback to 0 if not found
		
		var dist : float = sq_euclidean_distance(gesture_1.points[i], gesture_2.points[index])
		sat[i] = dist if i == 0 else sat[i-1] + dist
		lb[0] += (n - i) * dist
	
	var index_lb : int = 1
	for j in range(step, n, step):
		lb[index_lb] = lb[0] + j * sat[n - 1] - n * sat[j - 1]
		index_lb += 1
		
	return lb

func cloud_distance(points_1 : Array[Vector3i], points_2 : Array[Vector3i], start_index : int, min_so_far : float) -> float:
	var n : int = points_1.size()
	var indexes_not_matched : Array[int] = []
	indexes_not_matched.resize(n)
	for j in range(0, n):
		indexes_not_matched[j] = j
	
	var sum_dist : float = 0.0
	var i : int = start_index
	var weight : int = n
	var index_not_matched : int = 0
	
	while weight > 0:
		var best_index : int = -1
		var min_dist : float = INF
		for j in range(index_not_matched, n):
			var dist : float = sq_euclidean_distance(Vector3(points_1[i]), Vector3(points_2[indexes_not_matched[j]]))
			if dist < min_dist:
				min_dist = dist
				best_index = j
				
		indexes_not_matched[best_index] = indexes_not_matched[index_not_matched]
		sum_dist += weight * min_dist
		weight -= 1
		
		if early_abandoning and sum_dist >= min_so_far:
			return sum_dist
		
		i = (i + 1) % n
		index_not_matched += 1
	
	return sum_dist

func sq_euclidean_distance(a : Vector3, b : Vector3) -> float:
	return pow((a.x - b.x), 2) + pow((a.y - b.y), 2)
