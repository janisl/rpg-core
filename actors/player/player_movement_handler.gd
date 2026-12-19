class_name PlayerMovementHandler
extends MovementHandler

@export_group("References")
@export var player: Player


func _apply_smooth_step(height_change: float) -> void:
	player.camera_controller.smooth_step(height_change)
