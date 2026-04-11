extends Node2D

@onready var trace = $Trace # La Line2D

var position_curseur : Vector2
var sensibilite : float = 500.0

func _ready():
	position_curseur = Vector2(256, 256) 
	trace.clear_points()

func _process(delta):	
	position_curseur += sensibilite * delta
	
	trace.add_point(position_curseur)
