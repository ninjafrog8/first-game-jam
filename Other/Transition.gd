extends Node2D
onready var anim = get_node("CanvasLayer/AnimationPlayer")

func changeScene(target: String) -> void:
	anim.play("load")
	yield(anim, "animation_finished")
	get_tree().change_scene(target)
	anim.play_backwards("load")
