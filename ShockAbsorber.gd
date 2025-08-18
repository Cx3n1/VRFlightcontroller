class_name ShockAbsorber extends Node3D

@export var main_body: RigidBody3D
@export var landing_ray : RayCast3D

@export var shock_absorber_length : float = 1
@export var shock_rest_length : float = 0.5
@export var shock_absorber_collapse_length : float = 0.1
@export var max_shock_absorbtion_force : float = 50
@export var shock_absorbtion_curve : Curve

@export var spring_coeff : float = 0.5

var w : float
var v0 : float
var x0 : float #distance from rest length



func _input(event):
	if event.is_action_pressed("ui_accept"):
		Engine.time_scale = 3
	
	if event.is_action_released("ui_accept"):
		Engine.time_scale = 1


func _ready():
	landing_ray.target_position = Vector3(0, -shock_absorber_length, 0)

var first_enter = true

var prev_position

func _physics_process(delta):
	if !landing_ray.is_colliding():
		v0 = 0
		x0 = 0
		first_enter = true
		return
	
	w = sqrt(spring_coeff/main_body.mass)
	
	var collision_point = landing_ray.get_collision_point()
	
	var collision_point_to_body = landing_ray.global_position - collision_point
	
	var point_to_body_normal = collision_point_to_body.normalized()
	
	if first_enter:
		first_enter = false
		prev_position = collision_point_to_body
		return
	
	var current_distance = (prev_position - collision_point_to_body).length()
	
	var damping_force = point_to_body_normal*current_distance*500
	
	prev_position = collision_point_to_body
	
	
	var collision_length = shock_absorber_length - collision_point_to_body.length()
	
	v0 = main_body.linear_velocity.dot(point_to_body_normal)
	x0 = shock_rest_length - collision_point_to_body.length()
	
	var equalizing_force = x0*point_to_body_normal*5
	
	print(collision_point_to_body.length())
	print("force: ", equalizing_force + damping_force)
	print("eq_force: ", equalizing_force)
	print("damp_force: ", damping_force)
	#
	#print("x0: ", x0)
	#print("v0: ", v0)
	#print("w: ", w)
	#
	#var accel = w*(w*((w*x0 + v0)*delta - x0) - 2*v0)*exp(-w*delta)
	#var final = accel*main_body.mass
	#print("accel: ", final)
	#
	main_body.apply_central_impulse(equalizing_force + damping_force)#point_to_body_normal*final)
	
	#var ratio = collision_length/shock_absorber_length
	#
	#var sample = shock_absorbtion_curve.sample(ratio)
	#
	#
	#main_body.apply_central_force(collision_point_to_body.normalized()*(sample*max_shock_absorbtion_force))
	#
	#print("collision_point: ", collision_point)
	#print("collision_point_to_body: ", collision_point_to_body)
	#print("collision_length: ", collision_length)
	#print("ratio: ", ratio)
	#print("sample: ", sample)
	
