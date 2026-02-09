class_name ShockAbsorber extends Node3D

@export var main_body: RigidBody3D
@export var landing_rays : Array[RayCast3D]

@export var shock_absorber_length : float = 1
@export var shock_absorber_collapse_length : float = 0.02
@export var shock_rest_length : float = 0.5
@export var damping_force : float = 30
@export var spring_force : float = 30
@export var cutoff_angle : float = 30 ## angle after which we cuttoff forces

@export var debug_lines : bool = false
@export var turn_off : bool = false
@export var only_by_approval : bool = true

@export var indicator_node : Node3D

# optimizing object creation
var _first_enter = true
var _prev_position = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
var _ray_position
var _collision_point_to_body
var _ray_normal
var _corrected_point
var _delta_from_previous
var _delta_from_rest
var _damping_force
var _equalizing_force

var _virtual_center = Vector3.ZERO

var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

func _input(event):
	if event.is_action_pressed("ui_accept"):
		Engine.time_scale = 0.25
	elif event.is_action_released("ui_accept"):
		Engine.time_scale = 1
	
	
	pass

func _ready():
	print(landing_rays.size())
	
	for ray in landing_rays:
		_virtual_center += ray.position
	_virtual_center /= landing_rays.size()
	main_body.center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	main_body.center_of_mass = _virtual_center
	#for landing_ray in landing_rays:
		#landing_ray.target_position = Vector3(0, -(shock_absorber_length + shock_absorber_collapse_length), 0)
	#landing_ray.position = landing_ray.position - landing_ray.basis * Vector3(0, shock_absorber_collapse_length, 0)
	pass

func _process(delta):
	if !debug_lines || _corrected_point == null:
		return
	
	#DebugDraw3D.draw_line(_ray_position, _corrected_point, Color.BLUE)
	DebugDraw3D.draw_line(main_body.position, main_body.position + _damping_force, Color.YELLOW)
	DebugDraw3D.draw_line(main_body.position, main_body.position + _equalizing_force, Color.RED)
	

func get_input_direction() -> Vector2:
	var dir := Vector2.ZERO

	dir.x = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	dir.y = Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")

	if dir != Vector2.ZERO:
		dir = dir.normalized()
	
	return dir

var offset = 0

func _physics_process(delta):
	var input = get_input_direction()
	var input_force = Vector3(input.x, input.y, 0)*100
	var colliding = false
	var pos = Vector3.ZERO
	var count = 0
	#main_body.apply_central_force(input_force)
	
	if turn_off:
		return
	
	_equalizing_force = Vector3.ZERO
	_damping_force = Vector3.ZERO
	var size = landing_rays.size()
	var final_offset = Vector3.ZERO
	for i in range(size):
		## if at least one of the rays isn't colliding shock absorber doesn't work
		if !landing_rays[i].is_colliding():
			#_reset_state()
			continue
		count += 1
		_ray_position = landing_rays[i].global_position
		pos += landing_rays[i].position
		
		# correct collision point
		_ray_normal = landing_rays[i].to_global(Vector3.DOWN) - _ray_position
		_corrected_point = _ray_normal.dot(landing_rays[i].get_collision_point() - _ray_position)*_ray_normal + _ray_position
		
		_collision_point_to_body = _ray_position - _corrected_point
		
		if _first_enter:
			if i == size - 1:
				_first_enter = false
			_prev_position[i] = _collision_point_to_body
			continue
		
		#if _collision_point_to_body.angle_to(landing_rays[i].get_collision_normal()) > deg_to_rad(cutoff_angle):
			## cut off
			#_reset_state()
			#return
		
		_delta_from_previous = _prev_position[i] - _collision_point_to_body
		_delta_from_rest     = (shock_rest_length - _collision_point_to_body.length())*_collision_point_to_body.normalized()
		
		var offst = (_ray_position - (main_body.global_position + _virtual_center)).normalized()*_delta_from_rest*5
		final_offset += offst/count
		
		_equalizing_force += _delta_from_rest*spring_force/size*main_body.mass*gravity
		_damping_force    += _delta_from_previous*damping_force/size*main_body.mass*gravity
		
		_prev_position[i] = _collision_point_to_body
	
	#final_offset = final_offset/
	
	var position_offset = pos - _virtual_center
	
	position_offset *= 0.01
	offset = input.x*0.5
	var global_offset = main_body.global_position + final_offset + offset*Vector3.RIGHT
	
	#indicator_node.global_position = pos
	
	DebugDraw3D.draw_line(global_offset - Vector3.DOWN, global_offset, Color.BLUE)
	
	#main_body.apply_central_force((_equalizing_force + _damping_force))
	print(main_body.mass*gravity)
	main_body.apply_force(_equalizing_force, global_offset)
	main_body.apply_central_force(_damping_force)
	_equalizing_force = Vector3.ZERO
	_damping_force = Vector3.ZERO


func _reset_state():
	_first_enter = true
	_equalizing_force = Vector3.ZERO
	_damping_force = Vector3.ZERO


func _on_damping_strength_value_changed(value):
	damping_force = value


func _on_spring_strength_value_changed(value):
	spring_force = value


func _on_gravity_scale_value_changed(value):
	main_body.gravity_scale = value
