extends KinematicBody2D
var isColliding
var collisions = []
var justSpawned = 0.0
var spawnPosition = null
signal colliding
var opposites = ["Down","Right","Up","Left"]
func isOpposite(opposite1,opposite2):
	var listPosition = opposites.find(opposite1,0)
	if listPosition >= 2:
		return opposites[listPosition-2] == opposite2
	else:
		return opposites[listPosition+2] == opposite2
func _ready():
	for cast in $Raycasts.get_children():
		cast.add_exception(self)
func _physics_process(delta):
	if justSpawned == 1.0:
		spawnPosition = position
	if justSpawned >= 0:
		justSpawned -= delta
	move_and_collide(Vector2(0,0))
	isColliding = false
	collisions = []
	#get_node("CollisionShape2D").disabled = true
	for cast in $Raycasts.get_children():
		if cast.is_colliding():
			if cast.get_collider().name == "BoxBody":
				for col in cast.get_collider().collisions:
					if col == cast.name:
						collisions.append(cast.name)
			elif cast.get_collider().name != "BlobBody":
				isColliding = true
				collisions.append(cast.name)
			if cast.get_collider().name == "BlobBody":
				if cast.get_collider().get_node("Flip/AnimationPlayer").current_animation.substr(0,4) != "Move":
					if justSpawned > 0:
						position = spawnPosition
			else:
				if justSpawned > 0:
					position = spawnPosition
	#			for child in get_parent().get_parent().get_children():			
	#				if child.is_connected("colliding",self,"_on_OthersColliding"):
	#					child.disconnect("colliding",self,"_on_OthersColliding")
	#			 cast.get_collider().connect ("colliding",self,"_on_OthersColliding")
	#emit_signal("colliding", colliderNormals)
"""func _on_OthersColliding(normals):
	for OtherNormal in normals:
		for myNormal in colliderNormals:
			if are_normals_opposite(OtherNormal,myNormal):
				colliderNormals.append(OtherNormal)"""
			
