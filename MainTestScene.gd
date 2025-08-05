extends Node3D


signal focus_lost
signal focus_gained
signal pose_recentered

@export var max_refresh_rate : int = 90

var xr_interface  : OpenXRInterface
var xr_is_focused : bool = false 

func _ready():
    _initialize_xr_viewport()
    
    #TODO: set physics ticks according to headset refresh rate
    #Engine.physics_ticks_per_second = 90
    
func _initialize_xr_viewport():
    xr_interface = XRServer.find_interface("OpenXR")
    #assert(not xr_interface or not xr_interface.is_initialized(), "OpenXR not initialized, please check if your headset is connected")

    print("OpenXR instantiated fucker!!!")
    
    var vp : Viewport = get_viewport()
    
    # we set view port to use xr
    vp.use_xr = true
    
    # turn of v-sync since its handled by OpenXR
    DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)

    # enable VRS (Variable Rate Shading - optimisation which would limit amount of shaders used per pixel region on less-important/less-detailed areas where user isn't looking)
    # so basically if headset supports eye tracking we enable more detail to the direction of where eyes ar focused and less detail where they aren't thus reducing overhead
    if RenderingServer.get_rendering_device():
        vp.vrs_mode = Viewport.VRS_XR
    elif int(ProjectSettings.get_setting("xr/openxr/foveation_level")) == 0:
        # Foviation is technique of using VRS according to eye focus, (you can also use content-based VRS so high shading rate would be on more complex stuff but we need foviated now)
        push_warning("OpenXR: Recommended setting Foviation level to High in Project Settings")
    
    xr_interface.session_begun.connect(_on_openxr_session_begun)
    xr_interface.session_visible.connect(_on_openxr_visible_state)
    xr_interface.session_focussed.connect(_on_openxr_focused_state)
    xr_interface.session_stopping.connect(_on_openxr_stopping)
    xr_interface.pose_recentered.connect(_on_openxr_pose_recentered)
    
    # Change our main viewport to output to the HMD
    get_viewport().use_xr = true

# handle OpenXR session ready
func _on_openxr_session_begun() -> void:
    _set_highest_allowed_refresh_rate_and_sync_to_physics_rate()
    
    ## might do other stuff to here:

func _on_openxr_visible_state() -> void:
    # so this state always happens at the startup
    # but on second time its eiter player took of headset or entered menu
    if xr_is_focused:
        print("lost focus")
        
        xr_is_focused = false
        
        # pause the game
        get_tree().paused = true
        
        focus_lost.emit()
        

func _on_openxr_focused_state() -> void:
    # this state happens at the end of startup or when headset is put back on and menu is exited
    print("focused again")
    xr_is_focused = true
    
    # unpause the game
    get_tree().paused = false
    
    focus_gained.emit()
    

func _on_openxr_stopping() -> void:
    # depends on platform, on some this state is enterend when taking of headset
    # on some it only happens when you close the game
    print("stopped")

func _on_openxr_pose_recentered() -> void:
    XRServer.center_on_hmd(XRServer.RESET_BUT_KEEP_TILT, true)
    pose_recentered.emit()


func _set_highest_allowed_refresh_rate_and_sync_to_physics_rate():
    # get current refresh rate
    var current_refresh_rate = xr_interface.display_refresh_rate
    
    if current_refresh_rate > 0:
        print("current refresh rate: ", str(current_refresh_rate))
    else:
        print("no refresh rate given")
    
    var new_rate = current_refresh_rate
    var available_rates : Array = xr_interface.get_available_display_refresh_rates()
    
    # setup highest refresh rate if possible
    if available_rates.size() == 0:
        print("no different refresh rates supported")
    elif available_rates.size() == 1:
        new_rate = available_rates[0]
    else:
        for rate in available_rates:
            if rate > new_rate and rate <= max_refresh_rate:
                new_rate = rate
    
    if current_refresh_rate != new_rate:
        print("new refresh rate set to ", str(new_rate))
        xr_interface.display_refresh_rate = new_rate
        current_refresh_rate = new_rate
    
    # now match physics rate to headset refresh rate
    Engine.physics_ticks_per_second = current_refresh_rate
    
    
    
    
