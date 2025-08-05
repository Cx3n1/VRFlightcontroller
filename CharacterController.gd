class_name CharacterController extends RigidBody3D


@export var speed : float = 500
@export var rotation_speed : float = 5

@export var camera : XRCamera3D

@export var xr_origin : XROrigin3D

@export var leftController : GripController
@export var rightController : GripController

var inpt : Vector2

func _ready():
    #leftController.input_vector2_changed.connect(_on_left_joystick_axis_changed)
    rightController.input_vector2_changed.connect(_on_right_joystick_axis_changed)
    pass

@export var op : Label3D

var right
var up
var forward


@export var thrusted_sound : AudioStreamPlayer3D
@export var rotation_sound : AudioStreamPlayer3D

func _process(delta):
    #TODO: lerp towards velocity
    
    pass

func _physics_process(delta):
    #if abs(inpt.x) < 0.1:
        #inpt.x = 0
    #if abs(inpt.y) < 0.1:
        #inpt.y = 0
    #
    ##op.text = name + " " + str(_input)
    ##velocity = (camera.transform.basis.x * inpt.x - camera.transform.basis.z * inpt.y) * speed*delta
    #
    #var normal = -Vector3.UP
    #
    #var cam_forward = -camera.global_transform.basis.z
#
    ## Step 2: Project camera forward onto the plane defined by the normal
    #var projected_forward = (cam_forward - normal * cam_forward.dot(normal)).normalized()
#
    ## Step 3: Create orthonormal basis
    #right = normal.cross(projected_forward).normalized()
    #up = normal.normalized()
    #forward = projected_forward
#
    ## Step 4: Construct basis (rotation)
    ##var basis = Basis(right, up, forward) # X = right, Y = up, Z = forward
    #
    #velocity = (right * inpt.x + forward * inpt.y) * speed*delta
    #
    #move_and_slide()

    #var left_impulse = -leftController.calc_position(delta)
    var right_impulse = rightController.calc_position(delta)
    var rotation_delta : Quaternion = leftController.calc_rotation(delta)

    print("raw: " + str(right_impulse))
    print("transformed: " + str(self.basis.x*right_impulse.x + self.basis.y*right_impulse.y + self.basis.z*right_impulse.z))
    
    set_audio_volume(thrusted_sound, right_impulse.length()/rightController.max_force)

    apply_central_impulse(_convert_to_local(right_impulse))
    #rotate_node_camera_aligned(self, camera, inpt, 1, delta)
    var angular_speed = get_rotation_torque(self, rotation_delta, delta)

    set_audio_volume(rotation_sound, angular_speed.length()/rotation_speed)

    apply_torque_impulse(angular_speed)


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
        op.text = name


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
