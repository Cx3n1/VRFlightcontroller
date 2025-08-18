class_name SheerIndicator extends Node3D

func indicate_speed(speed: Vector3):
	if speed.x >= 0:
		$left.indicate_speed(0)
		$right.indicate_speed(speed.x)
	else:
		$left.indicate_speed(abs(speed.x))
		$right.indicate_speed(0)
	
	if speed.y >= 0:
		$up.indicate_speed(speed.y)
		$down.indicate_speed(0)
	else:
		$up.indicate_speed(0)
		$down.indicate_speed(abs(speed.y))
	
