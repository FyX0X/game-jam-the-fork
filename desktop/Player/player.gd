extends Node3D
class_name Player

signal stats_changed(hp: float, mp: float)

@export var max_health: float = 100
@export var health_regen: float = 1
@export var max_mana: float = 100
@export var mana_regen: float = 5
@export var player_id: int = 0
var mana: float
var health: float
var alive: bool


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	health = max_health
	mana = max_mana
	alive = true
<<<<<<< HEAD
#	Detection.sort_demande.connect(_spell_action)
=======
	hide()
	stats_changed.emit(health, mana)
>>>>>>> 839da905deb83c21555009daca556ee1f7abdacf

func _spell_action(spell: Spell):
	print("_spell_action connected.")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if !alive:
		return
	
	health += health_regen * delta
	mana += mana_regen * delta
	stats_changed.emit(health, mana)



func take_damage(amount: float):
	health -= amount
	$AnimationPlayer.play("Hurt")
	if health <= 0:
		die()

func die():
	alive = false
	health = 0
	mana = 0
	stats_changed.emit(health, mana)
	hide()
