class_name GripController extends XRController3D


@export var paw : Paw

@export var grab_area : Area3D
@export var collision_area : Area3D

## max distance of hands
@export var max_distance : float = 1.0
## max amount of force exerted by max distance displacement
@export var max_force : float = 10

## amount diplacement is calculated per second
@export var displacement_refresh_rate = 25

@export var indicator : MeshInstance3D

var _curr_time = 0

var _current_state : state

var _currend_grab_position : Vector3
var _current_grab_rotation : Quaternion

enum state {
    Idle,
    Grabbing,
}

func _ready():
    self.input_float_changed.connect(_on_float_changed)
    #collision_area.area_entered.connect(_on_hand_touching)
    #collision_area.body_entered.connect(_on_static_body_entered)
    #collision_area.body_exited.connect(_on_static_body_exited)
    #collision_area.area_exited.connect(_on_hand_not_touching)
    indicator.hide()

func calc_position(delta) -> Vector3:
    if _current_state != state.Grabbing:
        return Vector3.ZERO
    
    _curr_time += delta
    
    if _curr_time < 1/displacement_refresh_rate:
        return Vector3.ZERO
    
    _curr_time = 0
    
    var displacement_delta : Vector3 = (self.position - _currend_grab_position)
    
    var clamped_length = clampf(displacement_delta.length(), 0, max_distance)
    
    displacement_delta = displacement_delta.normalized()*(clamped_length/max_distance*max_force)
    
    #self.global_position = _currend_grab_position
    
    return displacement_delta
    

#func _physics_process(delta):
    #if _current_state == state.Grabbing:
        ##TODO: any movement of hand should be transformed to 
        #var displacement_delta = _currend_grab_position - self.global_position
        #
        #player.global_position += displacement_delta
    #
        #self.global_position = _currend_grab_position        

func calc_rotation(delta) -> Quaternion:
    if _current_state != state.Grabbing:
        return Quaternion.IDENTITY
    
    return quaternion * _current_grab_rotation.inverse()
    
func _on_float_changed(name: String, value: float):
    if name == "grip":
        if value > 0.1 && _current_state != state.Grabbing:
            _on_grab()
            _current_state = state.Grabbing
        if value < 0.1 && _current_state == state.Grabbing:
            _on_release()
            _current_state = state.Idle

func _on_grab():
    _curr_time = 0
    paw.grip()
    indicator.show()
    indicator.position = self.position
    _currend_grab_position = self.position
    _current_grab_rotation = self.quaternion

func _on_release():
    paw.ungrip()
    indicator.hide()


func _on_hand_touching(area: Area3D):
    _current_state = state.Grabbing
    _on_grab()

func _on_hand_not_touching(area: Area3D):
    _current_state = state.Idle
    _on_release()


func _on_static_body_entered(area: StaticBody3D):
    #_current_state = state.Grabbing
    #_on_grab()
    pass

func _on_static_body_exited(area: StaticBody3D):
    #_current_state = state.Idle
    #_on_release()
    pass
