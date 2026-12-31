extends Node2D

onready var anim = $AnimationPlayer
onready var sprite = $Sprite
onready var col = $SpikeHitbox/Collision
onready var sparkAnim = get_node("spark/AnimationPlayer")
var state = "idle"
var timer = stateTimes[state]
var lastState
var firstPlay
const states = ["idle","warning","spike"]
const stateTimes = {"idle":2.5,"warning":2.0,"spike":1.0}
func _ready():
	pass
func _process(delta):
	timer -= delta
	if timer < 0:
		var listPos = states.find(state,0)
		if listPos == 2:
			state = states[0]
		elif listPos != -1:
			state = states[listPos + 1]
		else:
			if firstPlay == null:
				anim.play("idle")
				sparkAnim.play("spark")
				firstPlay = false
	if state != lastState:
		if state != "dead":
			timer = stateTimes[state]
			anim.play(state)
	if sprite.frame > 1 and sprite.frame < 6:
		col.disabled = false
	else:
		col.disabled = true
	lastState = state
