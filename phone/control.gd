extends Control


var udp = PacketPeerUDP.new()
# Replace with your PC's local IP address (e.g., "192.168.1.15")
var pc_ip = "10.45.72.52" 
var port = 8080
var can_send = true
var recording = false
var quiet_time = 0.0
var threshold = 10.0 # Minimum acceleration to start 'drawing'
var stop_delay = 0.2 # Wait 0.2s of stillness to end the gesture
var sensitivity = 10
var points = []

func _ready():
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	OS.request_permissions() 
	var err = udp.bind(port) 
	if err != OK:
		print("Erreur de bind : ", err)

func _process(delta):
	"""var bytes = "ping".to_utf8_buffer()
	udp.set_dest_address(pc_ip, port)
	udp.put_packet(bytes)"""
	"""var movement = detect_flick()
	# Bundle data into a dictionary
	if movement != "":
		if can_send:
			var bytes = movement.to_utf8_buffer()
			udp.set_dest_address(pc_ip, port)
			udp.put_packet(bytes)
			print("envoyé" + movement)"""
	if udp.get_available_packet_count() > 0:
		var packet = udp.get_packet()
		var message = packet.get_string_from_utf8()
		
		if message == "VIBRATION":
			Input.vibrate_handheld(500)
			
	var motion = (Input.get_accelerometer() - Input.get_gravity()).length()
	if motion > threshold:
		if not recording:
			recording = true
			send_to_pc("SPELL_BEGIN")
		var current_pos = get_air_coordinates()
		send_to_pc(current_pos)
		points.append(current_pos)
		quiet_time = 0.0
	else:
		if recording:
			quiet_time += delta
			if quiet_time >= stop_delay:
				send_to_pc("SPELL_END")
				recording = false

func get_air_coordinates() -> Vector2:
	# Use Pitch and Yaw (Euler angles) to define a 2D plane in front of the user
	var gyro = Input.get_gyroscope()
	var last_p = Vector2.ZERO if points.size() == 0 else points[-1]
	return last_p + Vector2(-gyro.y, gyro.z) * sensitivity # Sensitivity
	
func send_to_pc(data):
	var msg = ""
	
	if data is Vector2:
		# Format: "X,Y"
		msg = str(data.x) + "," + str(data.y)
	else:
		msg = str(data)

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
