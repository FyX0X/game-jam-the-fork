extends Control
class_name PlayerHUD

@onready var health_bar = $VBoxContainer/HealthBar
@onready var mana_bar = $VBoxContainer/ManaBar
@onready var name_label = $VBoxContainer/Label

func setup(player_id: int, max_health: float, max_mana: float):
	name_label.text = "Wizard " + str(player_id)
	health_bar.max_value = max_health
	health_bar.min_value = 0
	mana_bar.max_value = max_mana
	mana_bar.min_value = 0

func update_ui(hp: float, mana: float):
	health_bar.value = hp
	mana_bar.value = mana
