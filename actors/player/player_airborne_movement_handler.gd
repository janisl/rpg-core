class_name PlayerAirborneMovementHandler
extends Node

@export_group("References")
@export var player: Player

@export_group("Movement settings")
@export var air_control_speed := 4.0

@export_group("Effect settings")
@export var fall_velocity_threshold := -5.0
@export var fall_kick := 2.0


func _on_airborne_state_physics_processing(delta: float) -> void:
	var current_fall_velocity := player.velocity.y

	var speed := air_control_speed

	player.movement_handler.target_velocity = (
			player.global_transform.basis * Vector3(
				player.input_controller.move_input.x,
				0,
				player.input_controller.move_input.y)).normalized() * speed

	player.movement_handler.handle_air_movement(delta)

	if player.is_on_floor():
		if current_fall_velocity < fall_velocity_threshold:
			player.camera_effects.add_fall_kick(fall_kick)
		player.handle_landing(current_fall_velocity)


func _on_jumping_state_processing(_delta: float) -> void:
	if player.velocity.y < 0:
		player.state_chart.set_expression_property(&"is_jumping", false)
