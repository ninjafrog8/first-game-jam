extends Node2D

var blue = "10aee5"

onready var anim = $AnimationPlayer
onready var light = $Light
onready var collision = $StaticBody2D/BaseCollision
var open = false
var buttonState = false
var lightState = "Off"

func _ready():
	if get_parent().name == "Blue":
		light.modulate = blue
	get_parent().get_node("Button").connect("buttonState",self,"_buttonState")
func _buttonState(state):
	buttonState = state
func _process(delta):
	if buttonState != open:
		if open:
			anim.play_backwards("open" + lightState)
		else:
			anim.play("open" + lightState)
	if buttonState == true:
		open = true
		lightState = "Off"
		collision.disabled = true
	else:
		open = false
		lightState = "On"
		collision.disabled = false
