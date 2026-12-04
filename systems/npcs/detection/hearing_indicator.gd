extends DetectionIndicator

@onready var indicator: Sprite3D = $Indicator
@onready var value: Label3D = $Value

func update(current_value: float, threshold_value: float) -> void:
	var ratio: float = clamp(current_value / threshold_value, 0, 1)
	visible = (ratio >= 0.1)
	indicator.modulate = Color(1, 1, 1 - ratio)
	value.text = "%d" % (ratio * 100)
