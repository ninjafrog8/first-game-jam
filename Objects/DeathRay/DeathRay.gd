extends Node2D
onready var cast = get_node("Collision/RayCast2D")
onready var line = get_node("Line2D")
onready var ray = get_node("Ray")
const beamTime = 0.3
var timer = 0.9

var enabled = false
var justEnabled = false

func _ready():
	cast.add_exception(get_node("Collision"))
	
func _process(delta):
	timer -= delta
	if timer <= 0:
		enabled = false
		justEnabled = false
	else:
		enabled = true
	if enabled and justEnabled == false:
		justEnabled = true
		timer = beamTime
	line.clear_points()
	if enabled:
		$Machine.frame = 1
		$Ray.visible = true
		$RayTop.visible = true
		line.add_point(Vector2(0,-9))
		if cast.is_colliding():
			line.add_point(Vector2(0,cast.get_collision_point().y - 30))
			ray.position = Vector2(0,cast.get_collision_point().y -40)
	else:
		$Machine.frame = 0
		$Ray.visible = false
		$RayTop.visible = false
	print(enabled)
