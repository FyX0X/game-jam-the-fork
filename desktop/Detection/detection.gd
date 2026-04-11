extends Node

var udp = PacketPeerUDP.new()
var port = 8080

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var err = udp.bind(port)
	if err == OK:
		print("Serveur Udp en écoute sur le port : ", port)
	else:
		print("Erreur lors de l'ouverture du port udp : ", err)
		

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	while udp.get_available_packet_count() > 0:
		# On récupère le paquet
		var packet = udp.get_packet()

		# On le convertit en texte lisible
		var message = packet.get_string_from_utf8()

		# (Optionnel) On peut récupérer l'IP et le port de l'expéditeur
		var sender_ip = udp.get_packet_ip()
		var sender_port = udp.get_packet_port()
		print(packet)
		print("Message reçu -> %s" % [message])

		# Déclencher la fonction
		if message == "SORT_HAUT":
			tir_du_magicien()

func tir_du_magicien():
	print("Pif Paf ! Le magicien lance un sort vers le haut !")
