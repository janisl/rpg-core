class_name PlayerGroundMovementHandler
extends Node

const MIN_STEP_HEIGHT := 0.03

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

@export_group("Step settings")
@export var step_height := 0.5

var _speed := 0.0

var _snapped_to_stairs_last_frame := false
var _was_on_floor_last_frame := false

var _slide_vector := Vector2.ZERO


func save_state() -> Dictionary:
	return {
		&"speed" : _speed,
		&"snapped_to_stairs_last_frame" : _snapped_to_stairs_last_frame,
		&"was_on_floor_last_frame" : _was_on_floor_last_frame,
		&"slide_vector" : _slide_vector,
	}


func load_state(state: Dictionary) -> void:
	_speed = state.get(&"speed", 0.0)
	_snapped_to_stairs_last_frame = state.get(&"snapped_to_stairs_last_frame", false)
	_was_on_floor_last_frame = state.get(&"was_on_floor_last_frame", false)
	_slide_vector = state.get(&"slide_vector", Vector3.ZERO)


func _on_movement_state_physics_processing(_delta: float) -> void:
	player.state_chart.set_expression_property(
		&"on_ground",
		player.is_on_floor() or _snapped_to_stairs_last_frame)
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
	_was_on_floor_last_frame = false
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
		current_velocity = lerp(current_velocity, Vector2(direction.x, direction.z) * speed, acceleration)
	else:
		current_velocity = current_velocity.move_toward(Vector2.ZERO, deceleration)

	player.velocity.x = current_velocity.x
	player.velocity.z = current_velocity.y

	if not _snap_up_stairs_check(delta):
		player.move_and_slide()
		_snap_down_to_stairs_check()

	player.push_away_rigid_bodies()

	_was_on_floor_last_frame = true

	player.handle_movement_sound()

	var has_stamina := player.stamina_attribute.value >= player.stamina_attribute.jump_exhaustion
	if player.input_controller.jump_just_pressed and player.is_on_floor() and has_stamina:
		player.jump()


func _snap_up_stairs_check(delta: float) -> bool:
	if not player.is_on_floor() and not _snapped_to_stairs_last_frame:
		return false

	var up_check_result := PhysicsTestMotionResult3D.new()
	_run_body_test_motion(player.global_transform, Vector3(0, step_height * 2, 0), up_check_result)
	var test_step_height := up_check_result.get_travel().y

	var expected_move_motion: Vector3 = player.velocity * Vector3(1, 0, 1) * delta
	var step_pos_with_clearance := player.global_transform.translated(expected_move_motion + Vector3(0, test_step_height, 0))

	var down_check_result := PhysicsTestMotionResult3D.new()
	if not _run_body_test_motion(step_pos_with_clearance, Vector3(0, -test_step_height, 0), down_check_result):
		return false

	var step_collider := down_check_result.get_collider()
	if step_collider is CharacterBody3D:
		return false

	var top_of_step: Vector3 = step_pos_with_clearance.origin + down_check_result.get_travel()
	var measured_height := (top_of_step - player.global_position).y
	var collision_point_height := (down_check_result.get_collision_point() - player.global_position).y
	if (
			measured_height > step_height
			or measured_height > test_step_height
			or (measured_height <= MIN_STEP_HEIGHT and collision_point_height <= MIN_STEP_HEIGHT)
			or collision_point_height > step_height
			or collision_point_height > test_step_height
	):
		return false

	player.stairs_ahead_ray_cast.global_position = down_check_result.get_collision_point() + Vector3(0, step_height, 0) + expected_move_motion.normalized() * 0.1
	player.stairs_ahead_ray_cast.force_raycast_update()
	if not player.stairs_ahead_ray_cast.is_colliding() or _is_surface_too_steep(player.stairs_ahead_ray_cast.get_collision_normal()):
		return false

	player.global_position = top_of_step
	player.apply_floor_snap()
	_snapped_to_stairs_last_frame = true
	player.camera_controller.smooth_step(measured_height)
	return true


func _snap_down_to_stairs_check() -> void:
	var did_snap := false
	var floor_below := player.stairs_below_ray_cast.is_colliding() and not _is_surface_too_steep(player.stairs_below_ray_cast.get_collision_normal())

	if not player.is_on_floor() and player.velocity.y <= 0 and (_was_on_floor_last_frame or _snapped_to_stairs_last_frame) and floor_below:
		var body_test_result := PhysicsTestMotionResult3D.new()
		if _run_body_test_motion(player.global_transform, Vector3(0, -step_height, 0), body_test_result):
			var translate_y := body_test_result.get_travel().y
			player.position.y += translate_y
			player.apply_floor_snap()
			did_snap = true
			player.camera_controller.smooth_step(translate_y)

	_snapped_to_stairs_last_frame = did_snap


func _is_surface_too_steep(normal: Vector3) -> bool:
	return normal.angle_to(Vector3.UP) > player.floor_max_angle


func _run_body_test_motion(from: Transform3D, motion: Vector3, result: PhysicsTestMotionResult3D = null) -> bool:
	if not result:
		result = PhysicsTestMotionResult3D.new()

	var params := PhysicsTestMotionParameters3D.new()
	params.from = from
	params.motion = motion

	return PhysicsServer3D.body_test_motion(player.get_rid(), params, result)


func _can_sprint() -> bool:
	return player.stamina_attribute.value > 0 and (not player.wield_controller.wieldable or player.wield_controller.wieldable.aim_fraction == 0)
