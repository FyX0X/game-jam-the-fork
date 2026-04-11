extends Node2D

@onready var trace = $Trace # Ton noeud Line2D

# Variables pour gérer la taille et la position du dessin
var centre_ecran : Vector2
var premier_point_brut : Vector2 = Vector2.ZERO
var est_premier_point : bool = true

func _ready() -> void:
	# Ajuste ici le milieu de ton écran ou de ta zone de dessin
	centre_ecran = Vector2(256, 256) 
	trace.clear_points()
	
	# --- CONNEXION DES SIGNAUX ---
	# /!\ C'est ici que ça plantait la dernière fois.
	# Assure-toi que ton Autoload s'appelle EXACTEMENT "Detection" dans Projet > Paramètres du projet > Autoload
	Detection.debut_dessin.connect(_on_debut_dessin)
	Detection.point_recu.connect(_on_point_recu)
	Detection.fin_dessin.connect(_on_fin_dessin)

# --- LES FONCTIONS QUI DESSINENT ---

func _on_debut_dessin() -> void:
	print("🪄 Le dessin commence !")
	trace.clear_points()
	est_premier_point = true

func _on_point_recu(position_brute: Vector2) -> void:
	# Si c'est le premier point touché sur le téléphone, on le mémorise
	if est_premier_point:
		premier_point_brut = position_brute
		est_premier_point = false
	
	# On calcule de combien le doigt/téléphone a bougé depuis le premier point
	var mouvement_relatif = position_brute - premier_point_brut
	
	# On réduit la taille du mouvement par 2 pour être sûr que ça rentre dans l'écran
	# (Si c'est trop petit, mets 1.0. Si c'est encore trop grand, mets 0.2, etc.)
	var echelle = 0.5 
	
	# On place ce point au centre de notre écran Godot
	var position_finale = centre_ecran + (mouvement_relatif * echelle)
	
	# On ajoute enfin le point à la ligne
	trace.add_point(position_finale)

func _on_fin_dessin() -> void:
	print("✨ Le dessin est terminé ! Nombre de points : ", trace.get_point_count())
