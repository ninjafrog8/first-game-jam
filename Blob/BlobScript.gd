extends KinematicBody2D

var direction = "Backward"
#var directionDict = {"Backward":[2,2],"Left":[3,3],"Forward":[0,4],"Right":[1,1]}
var directionDict = {"Backward":2,"Left":3,"Forward":4,"Right":1}
var directionDict2 = {"Backward":2,"Left":3,"Forward":0,"Right":1}
var invertedDirectionDict = {2: "Backward", 3: "Left", 4: "Forward", 1: "Right"}
var invertedDirectionDict2 = {2: "Backward", 3: "Left", 0: "Forward", 1: "Right"}
var nextDirectionAnimation = {"Backward":"BackwardToSide", "Forward":"SideToForward"}
var flipped = false
var ClockwiseDirection = 0
var nextDirection
var animationReversed = false
var lastTiledPosition
var loadNextLevel = false
var levelLoadTimer = 0.5
var raycastExceptions = []
var deathPosition
var overrideInput = false
var lastPositions# = [Vector2(0,0),Vector2(0,0),Vector2(0,0),Vector2(0,0),Vector2(0,0),Vector2(0,0),Vector2(0,0),Vector2(0,0),Vector2(0,0),Vector2(0,0)]
var deathPositionLocal
const directionVectors = {0:Vector2(0,-8), 1:Vector2(8,0), 2: Vector2(0,8),3: Vector2(-8,0)}
var up
var down
var left
var right
const defaultRunCooldown = 0.05
const defaultWalkCooldown = 0.25
const buffer = 2
var defaultMoveCooldown = defaultWalkCooldown
var moveCooldown = defaultMoveCooldown

onready var animation = get_node("Flip/AnimationPlayer")
onready var sprite = get_node("Flip/Sprite")
onready var flip = get_node("Flip")
onready var raycast = get_node("CollisionDetect")
onready var rootNode = get_tree().get_root().get_children()[1]
onready var collisionBody = get_node("Collision")
onready var center = get_node("Flip/Sprite/BlobCenter")
onready var checkRay = get_node("CheckIfEmpty")

const boxPreload = preload("res://Objects/Box/Box.tscn")
#const playerPreload = preload("res://Blob/Blob.tscn")

var inputs = []
var inputsOrdered = []

var purple = "a511ef"

class Inputs:
	var inputs
	var inputsOrdered
	var lastTimePressed = -buffer
	var lastTimeJustPressed = -buffer
	var lastTimeReleased = -buffer
	var inpName
	var direction
	func inputPressed(press):
		if press == "pressed":
			if Input.is_action_pressed(inpName):
				lastTimePressed = 0
			return Input.is_action_pressed(inpName)
		elif press == "justPressed":
			if Input.is_action_just_pressed(inpName):
				lastTimeJustPressed = 0
			return Input.is_action_just_pressed(inpName)
		elif press == "released":
			if Input.is_action_just_released(inpName):
				lastTimeReleased = 0
			return Input.is_action_just_released(inpName)
	func wasPressedSinceBuffer(press):
		if press == "pressed":
			if lastTimePressed > -buffer:
				return true
			else:
				return false
		if press == "justPressed":
			if lastTimeJustPressed > -buffer:
				return true
			else:
				return false
		if press == "released":
			if lastTimeReleased > -buffer:
				return true
			else:
				return false
	func opposite():
		var listPosition = inputsOrdered.find(self,0)
		if listPosition >= 2:
			return inputsOrdered[listPosition - 2]
		else:
			return inputsOrdered[listPosition + 2]
var opposites = ["Down","Right","Up","Left"]
func isOpposite(opposite1,opposite2):
	var listPosition = opposites.find(opposite1,0)
	if listPosition >= 2:
		return opposites[listPosition-2] == opposite2
	else:
		return opposites[listPosition+2] == opposite2
func isSquareCol(checkPos):
	checkRay.position = checkPos
	checkRay.force_raycast_update()
	return checkRay.is_colliding()
func die():
	if animation.is_playing():
		animation.stop()
	deathPosition = get_global_position()
	deathPositionLocal = position
	animation.stop()
	animation.play("Backward" + "Death")
	yield(animation, "animation_finished")
	queue_free()
	var playerInstance = duplicate()
	rootNode.get_node("Blob").add_child(playerInstance)
	#for i in range(4):
	#	raycast.rotation_degrees = (i * 90)
	#	raycast.force_raycast_update()
	#	if raycast.is_colliding() == false:
			#position = directionVectors[i]
	findEmptySquare(playerInstance)
	animation.play("Grow")
	var boxInstance = boxPreload.instance()
	rootNode.get_node("Boxes").add_child(boxInstance)
	var boxSpawnPosition = localPosition(boxInstance.get_global_position(),deathPosition)
	boxInstance.position = boxSpawnPosition
	boxInstance.get_node("BoxBody").justSpawned = 1.0
	boxInstance.get_node("BoxBody").spawnPosition = boxSpawnPosition
func findEmptySquare(instance):
	var posi = lastPositions[len(lastPositions)-1]
	if posi == deathPositionLocal:
		lastPositions.erase(posi)
	posi = lastPositions[len(lastPositions)-1]
	if isSquareCol(posi) == false:
		instance.lastPositions = lastPositions
		instance.position = posi#get_global_position()# + directionVectors[i]#localPosition(playerInstance.get_global_position(),self.get_global_position() + directionVectors[i])
		instance.lastTiledPosition = posi
		instance.lastPositions.remove(0)
		if instance.lastPositions.find(instance.lastTiledPosition) == -1:
			instance.lastPositions.append(instance.lastTiledPosition)
	else:
		lastPositions.erase(posi)
		findEmptySquare(instance)
func _ready():
	animation.play("Grow")
	left = Inputs.new()
	left.inputs = inputs
	left.inpName = "left"
	left.direction = "Left"
	inputs.append(left)
	right = Inputs.new()
	right.inputs = inputs
	right.inpName = "right"
	right.direction = "Right"
	inputs.append(right)
	up = Inputs.new()
	up.inputs = inputs
	up.inpName = "up"
	up.direction = "Forward"
	inputs.append(up)
	down = Inputs.new()
	down.inputs = inputs
	down.inpName = "down"
	down.direction = "Backward"
	inputs.append(down)
	inputsOrdered = [left,up,right,down]
	up.inputsOrdered = inputsOrdered
	right.inputsOrdered = inputsOrdered
	left.inputsOrdered = inputsOrdered
	down.inputsOrdered = inputsOrdered
	sprite.modulate = purple
func directionToAnimationName(directio):
	if directio == "Backward" or directio == "Forward":
		return [directio,flipped]
	elif directio == "Right":
		return ["Side",true]
	else:
		return["Side",false]
func localPosition(globalSelfPos,globalObjPos):
	return globalObjPos - globalSelfPos
func faceDirection(newDirection):
	if animation.is_playing() == false or animation.current_animation.substr(0,4) == "Idle":
		ClockwiseDirection = directionDict[newDirection] - directionDict[direction]
		if (direction == "Forward" or direction == "Left") and (newDirection == "Forward" or newDirection == "Left"):
			ClockwiseDirection = directionDict[newDirection] - directionDict[direction]
		else:
			ClockwiseDirection = directionDict2[newDirection] - directionDict2[direction]
		if ClockwiseDirection > 1:
			ClockwiseDirection = 1
		elif ClockwiseDirection < -1:
			ClockwiseDirection = -1
		if (direction == "Forward" or direction == "Left") and (newDirection == "Forward" or newDirection == "Left"):
			nextDirection = invertedDirectionDict[directionDict[direction] + ClockwiseDirection]
		else:
			nextDirection = invertedDirectionDict2[directionDict2[direction] + ClockwiseDirection]
		if nextDirection == "Right" or direction == "Right":
			ClockwiseDirection *= -1
			flipped = true
		else:
			flipped = false
		if ClockwiseDirection > 0:
			if nextDirection == "Backward" or nextDirection == "Forward":
				animation.play("Face"+ nextDirectionAnimation[nextDirection])
			else:
				animation.play("Face"+ nextDirectionAnimation[direction])
			animationReversed = false
		else:
			if nextDirection == "Backward" or nextDirection == "Forward":
				animation.play_backwards("Face"+ nextDirectionAnimation[nextDirection])
			else:
				animation.play_backwards("Face"+ nextDirectionAnimation[direction])
			animationReversed = true
			#animation.queue("")
func _physics_process(delta):
	if loadNextLevel == true:
		if direction == "Backward":
			levelLoadTimer -= delta
			if levelLoadTimer < 0:
				Transition.changeScene("res://levels/Level" + str(int(rootNode.name.substr(5,6))+1) + ".tscn")
		else:
			faceDirection("Backward")
	if animation.current_animation.substr(0,4) == "Face":
		if animation.current_animation_position >= animation.current_animation_length - (delta * animation.playback_speed) and animationReversed == false:
			direction = nextDirection
		if animation.current_animation_position <= (delta * animation.playback_speed) and animationReversed == true:
			direction = nextDirection
	if animation.current_animation.substr(0,4) == "Move":
		if animation.current_animation == "MoveSide":
			if flipped:
				collisionBody.position.x = abs(center.position.x-3)
			else:
				collisionBody.position.x = -abs(center.position.x-3)
		if sprite.frame == 26:
			moveCooldown = defaultMoveCooldown
			#sprite.frame == 2
			animation.play("IdleBackward")
			position.y += 8
		if sprite.frame == 12:
			moveCooldown = defaultMoveCooldown
			#sprite.frame == 6
			animation.play("IdleSide")
			if flipped:
				position.x += 8
			else:
				position.x -= 8
		if sprite.frame == 19:
			moveCooldown = defaultMoveCooldown
			#sprite.frame == 13
			animation.play("IdleForward")
			position.y -= 8
		if sprite.frame == 26 or sprite.frame == 12 or sprite.frame == 19:
			lastTiledPosition = position
			if lastPositions != null:
				if len(lastPositions) >= 10:
					lastPositions.remove(0)
				if lastPositions.find(lastTiledPosition) == -1:
					lastPositions.append(lastTiledPosition)
			else:
				lastPositions = [lastTiledPosition]
	moveCooldown -= delta
	if moveCooldown < 0:
		moveCooldown = 0
	if moveCooldown == 0 and loadNextLevel == false and overrideInput == false:
		for inp in inputs:
			if inp.inputPressed("pressed"):
				if direction == inp.direction:
					raycast.clear_exceptions()
					raycastExceptions = []
					for child in get_parent().get_parent().get_node("Boxes").get_children():
						raycastExceptions.append(child.get_node("BoxBody"))
					raycast.rotation_degrees = directionDict[direction] * 90
					raycast.force_raycast_update()
					if raycast.is_colliding() and raycast.get_collider().name == "BoxBody":
						#for box in get_parent().get_parent().get_node("Boxes").get_children():
						#	print (box.get_node("BoxBody").collisions
						for col in raycast.get_collider().collisions:											
							if col == direction:
								raycastExceptions.erase(raycast.get_collider())
						#	if not box.get_node("BoxBody").is_connected("colliding",self,"_on_OthersColliding"):
						#	box.get_node("BoxBody").connect ("colliding",self,"_on_OthersColliding")
					for exception in raycastExceptions:
						raycast.add_exception(exception)
					raycast.force_raycast_update()
					if raycast.is_colliding() == false:
						animation.play("Move" + directionToAnimationName(inp.direction)[0])
						flipped = directionToAnimationName(inp.direction)[1]
						break
				else:
					faceDirection(inp.direction)
	if Input.is_action_pressed("run") and loadNextLevel == false:
		defaultMoveCooldown = defaultRunCooldown
		animation.playback_speed = 1.2
	else:
		defaultMoveCooldown = defaultWalkCooldown
		animation.playback_speed = 1
	if animation.is_playing() == false:
		animation.play("Idle"+directionToAnimationName(direction)[0])
		flipped = directionToAnimationName(direction)[1]
	if flipped:
		flip.scale.x = -1
	else:
		flip.scale.x = 1
	for inp in inputs:
		inp.inputs = inputs
		inp.lastTimePressed -= delta
		inp.lastTimeJustPressed -= delta
		inp.lastTimeReleased -= delta
		inp.inputPressed("pressed")
		inp.inputPressed("released")
		inp.inputPressed("justPressed")


func _on_Hitbox_area_entered(area):
	if area.name == "NextLevel":
		loadNextLevel = true
		faceDirection("Backward")
	if area.name == "SpikeHitbox":
		area.get_parent().state = "dead"
		overrideInput = true
		die()
		
