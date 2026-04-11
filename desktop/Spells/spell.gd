extends Node2D
class_name Spell

enum Element {
	NEUTRE,
	FEU,
	GLACE,
	FOUDRE,
	EAU
}

# Caractéristiques communes
@export var element: Element = Element.NEUTRE
@export var degats: int = 0
@export var cout_mana: int = 10

func _ready():
	print("Sort de type ", element, " initialisé.")

# Une fonction que tous les sorts utiliseront
func lancer_sort(enemy: BaseEnemy):
	enemy.take_damage(degats)
	print("Lancement du sort ! Dégâts prévus : ", degats)
