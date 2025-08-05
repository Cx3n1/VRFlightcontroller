extends Control

func _ready():
    
    var vec = Vector3(1, 1, 1).normalized()
    var op = Vector3(-1, -1, -1).normalized()
    
    print(round_to_significant_digits(0.4878787, 2))
    
    
    
func round_to_significant_digits(value: float, digits: int) -> float:
    if value == 0:
        return 0.0
    var scale = pow(10, digits - ceil(log(abs(value))/log(10)))
    return round(value * scale) / scale
