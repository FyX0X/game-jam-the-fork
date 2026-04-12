extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

# Il te faut probablement un bouton "Retour" ou "Fermer" dans ton menu Debug
func _on_close_pressed() -> void:
	hide() # Cache le menu debug et te laisse sur l'écran principal

func _on_edgar_pressed() -> void:
	# On accède à la variable pc_ip du script parent (le script principal)
	get_parent().pc_ip = "10.54.140.52"
	hide() # Optionnel : ferme le menu debug automatiquement après le choix

func _on_martin_pressed() -> void:
	get_parent().pc_ip = "10.54.140.173"
	hide()

func _on_robin_pressed() -> void:
	get_parent().pc_ip = "10.54.140.1"
	hide()
	
func _on_nael_pressed() -> void:
	get_parent().pc_ip = "10.54.140.58"
	hide()
