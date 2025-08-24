extends HSlider

@export var label: Label

signal new_value

func _on_value_changed(value):
	label.text = str(value)
