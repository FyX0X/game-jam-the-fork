extends Control


var udp = PacketPeerUDP.new()
# Replace with your PC's local IP address (e.g., "192.168.1.15")
var pc_ip = "10.45.72.52" 
var port = 8080

func _ready():
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	OS.request_permissions() 

func _process(_delta):
	# Capture sensor data (Vector3)
	var accel = Input.get_accelerometer()
	var gyro = Input.get_gyroscope()
	
	# Bundle data into a dictionary
	var data = {
		"accel": accel,
		"gyro": gyro
	}
	
	var test_data = "SORT_HAUT"
	
	# Send to PC
	var bytes = test_data.to_utf8_buffer()
	udp.set_dest_address(pc_ip, port)
	udp.put_packet(bytes)
	print("envoyé")
