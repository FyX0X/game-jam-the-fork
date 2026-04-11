extends Node

# --- LES SIGNAUX (Très important qu'ils soient tout en haut) ---
signal debut_dessin()
signal point_recu(position: Vector2)
signal fin_dessin()

var udp := PacketPeerUDP.new()
var port := 8080

func _ready() -> void:
	var err = udp.bind(port)
	if err == OK:
		print("🟢 Serveur UDP en écoute sur le port : ", port)
	else:
		print("🔴 Erreur lors de l'ouverture du port udp : ", err)

func _process(_delta: float) -> void:
	# Tant qu'on reçoit des paquets de ton téléphone
	while udp.get_available_packet_count() > 0:
		var packet = udp.get_packet()
		var message = packet.get_string_from_utf8()

		# On analyse le message
		if message == "SPELL_BEGIN":
			debut_dessin.emit()
			
		elif message == "SPELL_END":
			fin_dessin.emit()
			
		elif message.contains(","):
			var decoupage = message.split(",")
			
			# Si on a bien un X et un Y
			if decoupage.size() == 2:
				var x = decoupage[0].to_float()
				var y = decoupage[1].to_float()
				
				# On envoie les coordonnées sous forme de vecteur
				point_recu.emit(Vector2(x, y))
