extends Control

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


func _on_return_pressed() -> void:
	hide()


func _on_custom_ip_text_submitted(new_text: String) -> void:
	get_parent().pc_ip = new_text.strip_edges()
	print(get_parent().pc_ip)
	hide()
