extends Control


var udp = PacketPeerUDP.new()
# Replace with your PC's local IP address (e.g., "192.168.1.15")
#var pc_ip = "10.54.140.1" #Robin
var pc_ip = "10.54.140.52" #Edgar
#var pc_ip = "10.54.140.173" #Martin
var port = 8080
var can_send = true
var recording = false
var quiet_time = 0.0
var start_threshold = 12.0 # Minimum acceleration to start 'drawing'
var rotation_threshold = 0.5
var linear_threshold = 10
var stop_delay = 0.3
var sensitivity = 3
var points = []
var player_id = 1

func _ready():
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	OS.request_permissions() 
	var err = udp.bind(port) 
	if err != OK:
		print("Erreur de bind : ", err)

func _process(delta):
	if udp.get_available_packet_count() > 0:
		var packet = udp.get_packet()
		if packet.get_string_from_utf8() == "VIBRATION":
			Input.vibrate_handheld(500)

	# 1. CALCUL DES FORCES
	var linear_accel = (Input.get_accelerometer() - Input.get_gravity()).length()
	var rotation_speed = Input.get_gyroscope().length() # Vitesse de rotation (très fiable)
	
	# 2. DÉTECTION DU LANCEMENT (Coup sec / Flick)
	if linear_accel > start_threshold and not recording:
		recording = true
		send_to_pc("SPELL_BEGIN")
		quiet_time = 0.0

	# 3. MAINTIEN DU SORT (Correction pour mouvement vers le bas)
	if recording:
		# On reste en mode "recording" si on bouge (accel) OU si on pivote (gyro)
		# Le gyroscope empêche le sort de se couper lors d'un mouvement vers le bas fluide
		if linear_accel > linear_threshold or rotation_speed > rotation_threshold:
			quiet_time = 0.0 
			
			var current_pos = get_air_coordinates()
			send_to_pc(current_pos)
			points.append(current_pos)
		else:
			quiet_time += delta
			
		if quiet_time >= stop_delay:
			send_to_pc("SPELL_END")
			recording = false
			points = []

func get_air_coordinates() -> Vector2:
	# Use Pitch and Yaw (Euler angles) to define a 2D plane in front of the user
	var gyro = Input.get_gyroscope()
	var last_p = Vector2.ZERO if points.size() == 0 else points[-1]
	if player_id == 1:
		return last_p + Vector2(-gyro.x, gyro.z) * sensitivity
	else:
		return last_p + Vector2(gyro.x, gyro.z) * sensitivity
	
"""func get_air_coordinates() -> Vector2:
	var gyro = Input.get_gyroscope()
	var raw_accel = Input.get_accelerometer()
	var gravity = Input.get_gravity()
	var linear_accel = raw_accel - gravity
	
	var last_p = Vector2.ZERO if points.size() == 0 else points[-1]
	
	var direction = Vector2(-gyro.y, gyro.z)
	var speed_multiplier = 1.0 + (linear_accel.length() * 0.5)
	
	return last_p + (direction * sensitivity * speed_multiplier)
	"""
func send_to_pc(data):
	var content = ""
	if data is Vector2:
		content = str(data.x) + "," + str(data.y)
	else:
		content = str(data)

	# Formatage avec ID pour le multi-joueur (ex: "0:SPELL_BEGIN")
	var msg = str(player_id) + ":" + content
	
	var bytes = msg.to_utf8_buffer()
	udp.set_dest_address(pc_ip, port)
	udp.put_packet(bytes)
	print(msg)
	
func detect_flick():
	var raw_accel = Input.get_accelerometer()
	var gravity = Input.get_gravity()
	var linear_accel = raw_accel - gravity
	
	if linear_accel.y > 10:
		return "SORT_HAUT"
	if linear_accel.y < -15:
		return "SORT_BAS"
	return ""


func _on_edgar_pressed() -> void:
	pc_ip = "10.54.140.52"


func _on_martin_pressed() -> void:
	pc_ip = "10.54.140.173"


func _on_robin_pressed() -> void:
	pc_ip = "10.54.140.1"


func _on_player_1_pressed() -> void:
	player_id = 1


func _on_player_2_pressed() -> void:
	player_id = 2


func _on_nael_pressed() -> void:
	pc_ip = "10.54.140.58"


func _on_book_pressed() -> void:
	send_to_pc("TOGGLE_BOOK")


func _on_change_skin_pressed() -> void:
	send_to_pc("CHANGE_SKIN")
