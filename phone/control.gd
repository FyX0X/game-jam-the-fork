extends Control


var udp = PacketPeerUDP.new()
# Replace with your PC's local IP address (e.g., "192.168.1.15")
var pc_ip = "10.45.72.52" 
var port = 8080
var listen_port = 8081
var can_send = true

func _ready():
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	OS.request_permissions() 
	udp.bind(listen_port)

func _process(_delta):
	var movement = detect_flick()
	# Bundle data into a dictionary
	if movement != "":
		if can_send:
			var bytes = movement.to_utf8_buffer()
			udp.set_dest_address(pc_ip, port)
			udp.put_packet(bytes)
			print("envoyé" + movement)
	if udp.get_available_packet_count() > 0:
		var packet = udp.get_packet()
		var message = packet.get_string_from_utf8()
		
		if message == "VIBRATION":
			Input.vibrate_handheld(500)
		
	
	
func detect_flick():
	var raw_accel = Input.get_accelerometer()
	var gravity = Input.get_gravity()
	var linear_accel = raw_accel - gravity
	
	if linear_accel.y > 10:
		Input.vibrate_handheld(500)
		return "SORT_HAUT"
	if linear_accel.y < -10:
		Input.vibrate_handheld(500)
		return "SORT_BAS"
	return ""
