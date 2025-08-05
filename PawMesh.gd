class_name Paw extends Node3D


@export var default_color : Color
@export var grip_color : Color
@export var hand_mesh : MeshInstance3D


func _ready():
    ungrip()


func grip():
    (hand_mesh.get_surface_override_material(0) as StandardMaterial3D).albedo_color = grip_color

func ungrip():
    (hand_mesh.get_surface_override_material(0) as StandardMaterial3D).albedo_color = default_color
