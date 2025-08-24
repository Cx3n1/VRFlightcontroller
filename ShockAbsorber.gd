class_name ShockAbsorber extends Node3D

@export var main_body: RigidBody3D
@export var landing_ray : RayCast3D

@export var shock_absorber_length : float = 1
@export var shock_absorber_collapse_length : float = 0.02
@export var shock_rest_length : float = 0.5
@export var damping_force : float = 30
@export var spring_force : float = 30
@export var cutoff_angle : float = 30 ## angle after which we cuttoff forces

@export var debug_lines : bool = false

# optimizing object creation
var _first_enter = true
var _prev_position
var _ray_position
var _collision_point_to_body
var _ray_normal
var _corrected_point
var _delta_from_previous
var _delta_from_rest
var _damping_force
var _equalizing_force


func _ready():
	landing_ray.target_position = Vector3(0, -shock_absorber_length, 0)

func _process(delta):
	if !debug_lines || _corrected_point == null:
		return
	
	DebugDraw3D.draw_line(_ray_position, _corrected_point, Color.BLUE)
	DebugDraw3D.draw_line(main_body.position, main_body.position + _damping_force, Color.YELLOW)
	DebugDraw3D.draw_line(main_body.position, main_body.position + _equalizing_force, Color.RED)
	

func get_input_direction() -> Vector2:
	var dir := Vector2.ZERO

	dir.x = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	dir.y = Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")

	if dir != Vector2.ZERO:
		dir = dir.normalized()
	
	return dir

func _physics_process(delta):
	var input = get_input_direction()
	var input_force = Vector3(input.x, input.y, 0)*100*delta
	if !landing_ray.is_colliding():
		_reset_state()
		main_body.apply_central_force(input_force)
		return
	
	_ray_position = landing_ray.global_position
	
	# correct collision point
	_ray_normal = landing_ray.to_global(Vector3.DOWN) - _ray_position
	_corrected_point = _ray_normal.dot(landing_ray.get_collision_point() - _ray_position)*_ray_normal + _ray_position
	
	_collision_point_to_body = _ray_position - _corrected_point
	
	if _first_enter:
		_first_enter = false
		_prev_position = _collision_point_to_body
		return
	
	if _collision_point_to_body.angle_to(landing_ray.get_collision_normal()) > deg_to_rad(cutoff_angle):
		# cut off
		_reset_state()
		return
	
	#if _collision_point_to_body.length() < shock_absorber_collapse_length:
		#print(_collision_point_to_body.length())
		#print(_collision_point_to_body)
		## collapsed
		#_first_enter = true
		#return
	
	_delta_from_previous = _prev_position - _collision_point_to_body
	_delta_from_rest     = (shock_rest_length - _collision_point_to_body.length())*_collision_point_to_body.normalized()
	
	_equalizing_force = _delta_from_rest*spring_force
	_damping_force    = _delta_from_previous*damping_force
	
	_prev_position = _collision_point_to_body
	
	main_body.apply_central_force((_equalizing_force + _damping_force) + input_force)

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
