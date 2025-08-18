class_name SpeedIndicator extends Node3D

@export var segments : Array[MeshInstance3D]
@export var indication_sensitivity : Curve


var speed_segments
var speed_unit

signal hide_all

var segs = 0

func _ready():
	speed_segments = segments.size()
	speed_unit = 1.0/speed_segments
	activate_segments(0)

func indicate_speed(speed: float):
	activate_segments(ceil(indication_sensitivity.sample(speed)/speed_unit))

func activate_segments(segment_count : int):
	for i in range(speed_segments):
		segments[i].get_surface_override_material(0).set_shader_parameter("make_transparent",  (i >= segment_count))
