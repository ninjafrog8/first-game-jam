extends Node2D

var blue = "10aee5"
var red = "ff0000"

onready var anim = $AnimationPlayer
onready var light = $Light
var extend = false
var buttonState = false

func _ready():
	if get_parent().name == "Blue":
		light.modulate = blue
	if get_parent().name == "Red":
		light.modulate = red
	get_parent().get_node("Button").connect("buttonState",self,"_buttonState")
	anim.play("RESET")
func _buttonState(state):
	buttonState = state
func _process(delta):
	if buttonState != extend:
		if extend:
			light.frame = 5
			anim.play_backwards("extend")
		else:
			light.frame = 6
			anim.play("extend")
	if buttonState == true:
		extend = true
	else:
		extend = false
