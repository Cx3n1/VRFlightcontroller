class_name HandController extends XRController3D

@export var hand_visual : MeshInstance3D
@export var hand_grab_area : Area3D

@export var cameraPos : Label3D
@export var originPos : Label3D
@export var charPos : Label3D

var _items_in_hold_range : Dictionary

var grabbing : bool = false

var _current_state : state

enum state {
    Idle,
    Grabbing,
}

@export var charact : CharacterBody3D
@export var xrOrigin : XROrigin3D
@export var camera : Camera3D

func _process(delta):
    print(xrOrigin.global_position)
    cameraPos.text = "camera: " + str(camera.position) + "\nglobal: " + str(camera.global_position)
    #originPos.text = "origin: " + str(originPos.position) + "\nglobal: " + str(originPos.global_position)
    charPos.text = "char: " + str(charact.position) + "\nglobal: " + str(charact.global_position)
    
    pass

func _ready() -> void:
    hand_grab_area.area_entered.connect(_on_grab_area_entered)
    hand_grab_area.area_exited.connect(_on_grab_area_exited)
    self.button_pressed.connect(_on_button_pressed)


func _on_button_pressed(name : String) -> void:
    #debug_label.text = name
    if name == "":
        pass
    
    if !_items_in_hold_range.is_empty():
        grabbing = true
        _grab_all_items()


func _on_input_float_changed(name : String, value: float) -> void:
    #debug_label.text = "%s: %s" % [name, value]
    print("%s: %s" % [name, value])
    
    if _current_state == state.Grabbing && name == "grip" && value < 0.1:
        _release_all_items()
        _current_state = state.Idle
        
    if _current_state == state.Idle && name == "grip" && value > 0.1:
        _grab_all_items()
        _current_state = state.Grabbing    



func _on_button_released(name: String):
    
    grabbing = false
    _release_all_items()


func _grab_all_items():
    if _current_state == state.Grabbing:
        return
    
    XRServer.center_on_hmd(XRServer.RESET_BUT_KEEP_TILT, true)


func _release_all_items():
    pass

#### utility signals ####

func _on_grab_area_entered(area : Area3D):
    area.name
    _items_in_hold_range[area.name] = area

func _on_grab_area_exited(area : Area3D):
    _items_in_hold_range.erase(area.name)
