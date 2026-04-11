extends Node2D
class_name Spell

enum Element {
	NEUTRAL,
	FIRE,
	WATER,
	PLANTS,
	HOLY
}

# Caractéristiques communes
@export var element: Element = Element.NEUTRAL
@export var damage: int = 0
@export var mana_cost: int = 10

func _ready():
	print("Sort de type ", element, " initialisé.")

# Une fonction que tous les sorts utiliseront
func lancer_sort(enemy: BaseEnemy):
	enemy.take_damage(damage)
	print("Lancement du sort ! Dégâts prévus : ", damage)
