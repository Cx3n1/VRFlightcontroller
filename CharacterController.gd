class_name CharacterController extends RigidBody3D


@export var max_force : float = 3000
@export var speed_curve : Curve
@export var rotation_speed : float = 5
@export var rotation_curve : Curve

@export var camera : XRCamera3D

@export var xr_origin : XROrigin3D

@export var leftController : GripController
@export var rightController : GripController

@export var speedLabel : Label3D


@export var thrusted_sound : AudioStreamPlayer3D
@export var rotation_sound : AudioStreamPlayer3D

@export var blackout : Blackout

@export var speed_indicator : SheerIndicator

@export var landing_ray : RayCast3D
@export var shock_absorber_length : float = 1
@export var shock_absorber_break_length : float = 0.1
@export var max_shock_absorbtion_force : float = 1000
@export var shock_absorbtion_curve : Curve

var right
var up
var forward

var _one_handed_control : bool = false


var inpt : Vector2

func _ready():
	#leftController.input_vector2_changed.connect(_on_left_joystick_axis_changed)
	rightController.input_vector2_changed.connect(_on_right_joystick_axis_changed)
	rightController.button_pressed.connect(_on_button_pressed)
	

func _on_button_pressed(name : String):
	if name == "by_button":
		_one_handed_control = !_one_handed_control



func _process(delta):
	_update_speed_label()
	# if camera moves away from xr origin 1 meter we dim the view
	var location_offset = (xr_origin.global_position - camera.global_position).length()
	if  location_offset > 0.5:
		blackout.fade = clamp((location_offset - 0.1) / 0.1, 0.0, 1.0)
	else:
		blackout.fade = 0.0


func _update_speed_label():
	var velocity = round_to_significant_digits(self.linear_velocity.length(), 2)
	if velocity < 0.01:
		velocity = 0
	speedLabel.text = str(velocity) + "m/s"


var _cur_iter = 0
var every_iter = 10

var landing_distance = 1.5

func _physics_process(delta):
	#var left_impulse = -leftController.calc_position(delta)
	var right_input : Vector3 = rightController.calc_speed_delta(delta)
	var sample = (speed_curve.sample(right_input.length()))
	var move_force : Vector3 = right_input.normalized() * (sample * max_force * delta)
	
	
	var rotation_delta : Quaternion = leftController.calc_rotation(delta)
	if _one_handed_control:
		rotation_delta = rightController.calc_rotation(delta)

	set_audio_volume(thrusted_sound, sample)

	#speed_indicator.indicate_speed(speed_curve.sample(right_input.length()))

	#apply_central_impulse(_convert_to_local(move_force))
	
	#rotate_node_camera_aligned(self, camera, inpt, 1, delta)
	var angular_speed = get_rotation_torque(self, rotation_delta, delta)

	set_audio_volume(rotation_sound, angular_speed.length()/rotation_speed)

	apply_torque_impulse(angular_speed)
	
	_cur_iter += 1
	if _cur_iter >= every_iter:
		_cur_iter = 0
		speed_indicator.indicate_speed(sample*(map_on_local_basis(right_input.normalized())))
	
	apply_central_impulse(_convert_to_local(move_force))
	
	#var force = Vector3.ZERO
	## apply landing force
	#if landing_ray.is_colliding():
		#print("colliding")
	#
		#var collision_point = landing_ray.get_collision_point()
	#
		#var landing_delta_vector = self.global_position - collision_point
		#var compressed_length: float = landing_delta_vector.length()
		#
		#print("landing length: " + str(compressed_length))
	#
		#if compressed_length > shock_absorber_break_length && compressed_length < shock_absorber_length:
			#var ratio : float = compressed_length/shock_absorber_length
			#print("ratio: " + str(ratio))
			#print("multiplier: " + str(shock_absorbtion_curve.sample(ratio) * max_shock_absorbtion_force))
	#
			#force = landing_delta_vector.normalized() * (shock_absorbtion_curve.sample(ratio) * max_shock_absorbtion_force)
	#
	##apply_central_impulse(force)
		#print("force: " + str(force))
	
	
	#var velocity = compute_impulse(0.5, 0.2, 0.2, delta, (landing_delta_vector.length() - landing_distance)/2, 0.01)
	
	#apply_central_force(velocity*landing_delta_vector.normalized())

func compute_impulse(mass: float, spring_constant: float, damping_coefficient: float, time_step: float, initial_position: float, target_position: float) -> float:
	var omega = sqrt(spring_constant / mass)
	var zeta = damping_coefficient / (2.0 * sqrt(mass * spring_constant))
	var a: float
	var b: float

	const eps = 1e-5
	if zeta > 1.0 + eps:
		# Overdamped
		var za = -omega * zeta
		var zb = omega * sqrt(zeta * zeta - 1.0)
		var z1 = za - zb
		var z2 = za + zb
		var e1 = exp(z1 * time_step)
		var e2 = exp(z2 * time_step)
		var inv2zb = 1.0 / (2.0 * zb)
		var e1_2zb = e1 * inv2zb
		var e2_2zb = e2 * inv2zb
		a = e1_2zb * z2 - z2 * e2_2zb + e2
		b = -e1_2zb + e2_2zb
	elif zeta < 1.0 - eps:
		# Underdamped
		var omega_zeta = omega * zeta
		var alpha = omega * sqrt(1.0 - zeta * zeta)
		var exp_term = exp(-omega_zeta * time_step)
		var cos_t = cos(alpha * time_step)
		var sin_t = sin(alpha * time_step)
		var inv_alpha = 1.0 / alpha
		var exp_sin = exp_term * sin_t
		var exp_cos = exp_term * cos_t
		var exp_omz_sin = exp_term * omega_zeta * sin_t * inv_alpha
		a = exp_cos + exp_omz_sin
		b = exp_sin * inv_alpha
	else:
		# Critically damped
		var exp_term = exp(-omega * time_step)
		var t_exp = time_step * exp_term
		var t_exp_freq = t_exp * omega
		a = t_exp_freq + exp_term
		b = t_exp

	# Solve for initial velocity v0
	var v0 = (target_position - a * initial_position) / b
	# Impulse J = mass * v0
	return mass * v0

func map_on_local_basis(vector : Vector3):
	return (self.basis.x*vector)*self.basis.x + (self.basis.y*vector)*self.basis.y + (self.basis.z*vector)*self.basis.z


func set_audio_volume(audio_player: AudioStreamPlayer3D, volume: float):
	volume = clamp(volume, 0.05, 1.0)
   
	if volume <= 0.0:
		audio_player.volume_db = -80.0  # Effectively silent
	else:
	   # Linear interpolation from -40 dB to 0 dB
		audio_player.volume_db = lerp(-40.0, 0.0, volume)

func _convert_to_local(vector : Vector3):
	return self.basis.x*vector.x + self.basis.y*vector.y + self.basis.z*vector.z

func get_rotation_torque(node: Node3D, rotation_delta: Quaternion, delta: float, speed: float = rotation_speed):
	var current_quat = node.quaternion
	var target_quat = current_quat*rotation_delta
	#var new_quat = current_quat.slerp(target_quat, delta*speed)
	#node.quaternion = new_quat
	var axis = rotation_delta.get_axis()
	var angle = rotation_delta.get_angle()
	
	# Create angular velocity vector (axis * angle * speed)
	var angular_impulse = _convert_to_local(axis) * angle * speed * delta
	
	return angular_impulse


func _on_left_joystick_axis_changed(name: String, value: Vector2):
	pass



func _on_right_joystick_axis_changed(name: String, value: Vector2):
	if name == "primary":
		inpt = value


func combine_aligned(aligned1: Array, aligned2: Array) -> Vector3:
	var result = Vector3.ZERO
	var tmp
	for i in range(7):
		tmp = aligned1[i] + aligned2[i]
		if tmp < 0.1:
			continue
		result += tmp
	
	return result
 
func align_to_axis(vector : Vector3) -> Array:
	var x = Vector3(1, 0, 0)
	var y = Vector3(0, 1, 0)
	var z = Vector3(0, 0, 1)
	var xy = Vector3(1, 1, 0).normalized()
	var xz = Vector3(1, 0, 1).normalized()
	var yz = Vector3(0, 1, 1).normalized()
	var xyz = Vector3(1, 1, 1).normalized()
	
	var basis = [x, y, z, xy, xz, yz, xyz]
	
	var transformed = []
	
	for vec in basis:
		transformed.append(round_to_significant_digits(vector.dot(vec), 1)*vec)
	
	return transformed


func round_to_significant_digits(value: float, digits: int) -> float:
	if value == 0:
		return 0.0
	var scale = pow(10, digits - ceil(log(abs(value))/log(10)))
	return round(value * scale) / scale
