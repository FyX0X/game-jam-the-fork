extends Node

# --- SIGNALS ---
signal spell_started()
signal point_received(p_id , raw_position: Vector2)
signal spell_ended()
signal toggle_book(p_id:int)
signal change_skin(p_id:int)

var udp := PacketPeerUDP.new()
var port := 8080

func print_local_ip():
	# Returns an array of all IP addresses associated with the device
	var ips = IP.get_local_addresses()
	
	for ip in ips:
		# We want to ignore '127.0.0.1' (loopback) 
		# and only look for IPv4 addresses (which contain dots)
		if ip.contains(".") and not ip.begins_with("127"):
			print("Your Local IP is: ", ip)
			
func _ready() -> void:
	var err = udp.bind(port)
	if err == OK:
		print("🟢 UDP Server listening on port: ", port)
		print_local_ip()
	else:
		print("🔴 Error opening UDP port: ", err)

func _process(_delta: float) -> void:
	while udp.get_available_packet_count() > 0:
		var packet = udp.get_packet()
		var raw_message = packet.get_string_from_utf8()

		# Séparation de l'ID et du contenu
		var parts = raw_message.split(":")
		if parts.size() < 2: continue
		
		var p_id = parts[0].to_int()
		var message = parts[1]

		if message == "SPELL_BEGIN":
			spell_started.emit(p_id)
		elif message == "SPELL_END":
			spell_ended.emit(p_id)
		elif message.contains(","):
			var decoupage = message.split(",")
			if decoupage.size() == 2:
				var pos = Vector2(decoupage[0].to_float(), decoupage[1].to_float())
				point_received.emit(p_id, pos)
		elif message == "TOGGLE_BOOK":
			toggle_book.emit(p_id)
		elif message == "CHANGE_SKIN":
			print("Change skin received")
			change_skin.emit(p_id)
	
	if Input.is_action_just_pressed("p1_book"):
		toggle_book.emit(1)
	if (Input.is_action_just_pressed("p2_book")):
		toggle_book.emit(2)
