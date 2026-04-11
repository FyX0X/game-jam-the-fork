extends Node

# --- SIGNALS ---
signal spell_started()
signal point_received(raw_position: Vector2)
signal spell_ended()

var udp := PacketPeerUDP.new()
var port := 8080

func _ready() -> void:
	var err = udp.bind(port)
	if err == OK:
		print("🟢 UDP Server listening on port: ", port)
	else:
		print("🔴 Error opening UDP port: ", err)

func _process(_delta: float) -> void:
	while udp.get_available_packet_count() > 0:
		var packet = udp.get_packet()
		var message = packet.get_string_from_utf8()
		print(message)

		if message == "SPELL_BEGIN":
			spell_started.emit()
			
		elif message == "SPELL_END":
			spell_ended.emit()
			
		elif message.contains(","):
			var parts = message.split(",")
			
			if parts.size() == 2:
				var x = parts[0].to_float()
				var y = parts[1].to_float()
				
				point_received.emit(Vector2(x, y))
