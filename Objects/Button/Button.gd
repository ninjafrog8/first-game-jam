extends Node2D
var activated = false
onready var button = get_node("Button")
var color
var blue = "10aee5"
var red = "ff0000"
signal buttonState
func _ready():
	color = get_parent().name
	if color == "Blue":
		button.modulate = blue
	if color == "Red":
		button.modulate = red
	emit_signal("buttonState", false)
func _on_Area_body_entered(body):
	emit_signal("buttonState", true)
	activated = true
	button.frame = 2
func _on_Area_body_exited(body):
	emit_signal("buttonState", false)
	activated = false
	button.frame = 1
