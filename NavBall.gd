extends Node3D

@export var ball : Node3D


func _process(delta):
	# align towards global coordinates
	ball.global_transform.basis.x = Vector3.RIGHT
	ball.global_transform.basis.y = Vector3.UP
	ball.global_transform.basis.z = Vector3.BACK
	
	# apply rotation offset to account for external orientation
	var rotation_offset = Basis.from_euler(self.rotation)
	var global_offset = global_transform.basis * rotation_offset * global_transform.basis.inverse()
	ball.global_transform.basis = global_offset * ball.global_transform.basis
