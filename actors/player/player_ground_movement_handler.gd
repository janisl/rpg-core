class_name PlayerGroundMovementHandler
extends Node

@export_group("References")
@export var player: Player

@export_group("Movement settings")
@export var acceleration := 0.2
@export var deceleration := 0.5
@export var walking_speed := 4.0
@export var sprint_speed := 7.0
@export var crouch_speed := 2.0
@export var sliding_speed := 5.0 * 1.5
@export var sliding_decelation := 5.0 / 1.5

var _speed := 0.0

var _slide_vector := Vector2.ZERO


func save_state() -> Dictionary:
	return {
		&"speed" : _speed,
		&"slide_vector" : _slide_vector,
	}


func load_state(state: Dictionary) -> void:
	_speed = state.get(&"speed", 0.0)
	_slide_vector = state.get(&"slide_vector", Vector3.ZERO)


func _on_movement_state_physics_processing(_delta: float) -> void:
	player.state_chart.set_expression_property(
		&"on_ground",
		player.is_on_floor() or player.movement_handler._snapped_to_stairs_last_frame)
	player.state_chart.set_expression_property(
		&"try_sprint",
		player.input_controller.sprint_pressed and _can_sprint())
	player.state_chart.set_expression_property(
		&"have_move_input",
		player.input_controller.move_input.length() > 0)
	player.state_chart.set_expression_property(
		&"is_moving",
		player.input_controller.move_input.length() > 0 or player.velocity.length() >= 0.5)


func _on_grounded_state_entered() -> void:
	player.movement_handler._was_on_floor_last_frame = false
	player.jumped_from_slide = false


func _on_walking_state_entered() -> void:
	_speed = walking_speed


func _on_sprinting_state_entered() -> void:
	_speed = sprint_speed
	player.is_sprinting = true


func _on_sprinting_state_exited() -> void:
	player.is_sprinting = false


func _on_sneaking_state_entered() -> void:
	_speed = crouch_speed


func _on_sliding_state_entered() -> void:
	_speed = sliding_speed
	_slide_vector = player.input_controller.move_input
	player.is_sliding = true
	player.state_chart.set_expression_property(&"is_sliding", true)
	player.sliding_audio_player.play()


func _on_sliding_state_exited() -> void:
	player.is_sliding = false
	player.state_chart.set_expression_property(&"is_sliding", false)
	player.sliding_audio_player.stop()


func _on_grounded_state_physics_processing(delta: float) -> void:
	var speed := _speed
	var direction_2d: Vector2
	if player.is_sliding:
		direction_2d = _slide_vector
		_speed -= sliding_decelation * delta
	else:
		direction_2d = player.input_controller.move_input

	var current_velocity := Vector2(player.velocity.x, player.velocity.z)
	if direction_2d:
		var direction := Vector3(direction_2d.x, 0, direction_2d.y)
		direction = (player.global_transform.basis * direction).normalized()
		current_velocity = current_velocity.move_toward(Vector2(direction.x, direction.z) * speed, acceleration)
	else:
		current_velocity = current_velocity.move_toward(Vector2.ZERO, deceleration)

	player.velocity.x = current_velocity.x
	player.velocity.z = current_velocity.y

	player.movement_handler.handle_ground_movement(delta)

	player.handle_movement_sound()

	var has_stamina := player.stamina_attribute.value >= player.stamina_attribute.jump_exhaustion
	if player.input_controller.jump_just_pressed and player.is_on_floor() and has_stamina:
		player.jump()


func _can_sprint() -> bool:
	return player.stamina_attribute.value > 0 and (not player.wield_controller.wieldable or player.wield_controller.wieldable.aim_fraction == 0)
