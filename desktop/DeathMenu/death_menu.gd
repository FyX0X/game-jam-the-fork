extends Control

const GAME_SCENE_PATH = "res://main.tscn"

# On récupère le bouton switch (assure-toi que le nom correspond)
@onready var players_switch = $VBoxContainer/ModeMulti 

func _on_play_button_pressed():
	get_tree().change_scene_to_file(GAME_SCENE_PATH)

func _on_quit_button_pressed():
	get_tree().quit()

func _on_mode_multi_toggled(toggled_on: bool) -> void:
	# Astuce : tu peux utiliser directement "toggled_on" au lieu de "players_switch.button_pressed"
	if toggled_on:
		Global.nb_joueurs = 2
		print("Bouton activé : Mode 2 Joueurs")
	else:
		Global.nb_joueurs = 1
		print("Bouton désactivé : Mode Solo")


func _on_resart_pressed() -> void:
	pass # Replace with function body.


func _on_quit_pressed() -> void:
	pass # Replace with function body.
