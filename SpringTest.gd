extends Node3D

@export var A: RigidBody3D
@export var B: RigidBody3D

@export var k: float
@export var rest_len: float


func _physics_process(delta):
	#var distance = A.global_position - B.global_position
	#var x = rest_len - distance.length()
	#
	#B.apply_central_force(-k*x*delta*distance.normalized())
	#A.apply_central_force(k*x*delta*distance.normalized())
	pass
