class_name MovementHandler
extends Node3D

const MIN_STEP_HEIGHT := 0.03

@export_group("References")
@export var actor: Actor
@export var stairs_ahead_ray_cast: RayCast3D
@export var stairs_below_ray_cast: RayCast3D

@export_group("Ground movement settings")
@export var ground_acceleration := 15.0
@export var ground_deceleration := 30.0
@export var step_height := 0.5

@export_group("Air movement settings")
@export var air_acceleration := 1.5
@export var air_deceleration := 3.0

var target_velocity: Vector3

var _snapped_to_stairs_last_frame := false
var _was_on_floor_last_frame := false


func _ready() -> void:
	add_to_group("persist_component")


func save_state() -> Dictionary:
	return {
		&"snapped_to_stairs_last_frame" : _snapped_to_stairs_last_frame,
		&"was_on_floor_last_frame" : _was_on_floor_last_frame,
	}


func load_state(state: Dictionary) -> void:
	_snapped_to_stairs_last_frame = state.get(&"snapped_to_stairs_last_frame", false)
	_was_on_floor_last_frame = state.get(&"was_on_floor_last_frame", false)


func handle_ground_movement(delta: float) -> void:
	var accel := ground_acceleration if not target_velocity.is_zero_approx() else ground_deceleration
	var current_velocity := Vector2(actor.velocity.x, actor.velocity.z)
	current_velocity = current_velocity.move_toward(Vector2(target_velocity.x, target_velocity.z), accel * delta)
	actor.velocity.x = current_velocity.x
	actor.velocity.z = current_velocity.y

	if not _snap_up_stairs_check(delta):
		actor.move_and_slide()
		_snap_down_to_stairs_check()

	actor.push_away_rigid_bodies()

	_was_on_floor_last_frame = true


func handle_air_movement(delta: float) -> void:
	var current_fall_velocity := actor.velocity.y

	var current_velocity := Vector2(actor.velocity.x, actor.velocity.z)
	var accel := air_acceleration if not target_velocity.is_zero_approx() else air_deceleration
	current_velocity = current_velocity.move_toward(Vector2(target_velocity.x, target_velocity.z), accel * delta)

	actor.velocity.x = current_velocity.x
	actor.velocity.z = current_velocity.y

	actor.velocity += actor.get_gravity() * delta

	actor.push_away_rigid_bodies()
	actor.move_and_slide()

	if actor.is_on_floor():
		actor.handle_landing(current_fall_velocity)


func _snap_up_stairs_check(delta: float) -> bool:
	if not actor.is_on_floor() and not _snapped_to_stairs_last_frame:
		return false

	var up_check_result := PhysicsTestMotionResult3D.new()
	_run_body_test_motion(actor.global_transform, Vector3(0, step_height * 2, 0), up_check_result)
	var test_step_height := up_check_result.get_travel().y

	var expected_move_motion: Vector3 = actor.velocity * Vector3(1, 0, 1) * delta
	var step_pos_with_clearance := actor.global_transform.translated(expected_move_motion + Vector3(0, test_step_height, 0))

	var down_check_result := PhysicsTestMotionResult3D.new()
	if not _run_body_test_motion(step_pos_with_clearance, Vector3(0, -test_step_height, 0), down_check_result):
		return false

	var step_collider := down_check_result.get_collider()
	if step_collider is CharacterBody3D:
		return false

	var top_of_step: Vector3 = step_pos_with_clearance.origin + down_check_result.get_travel()
	var measured_height := (top_of_step - actor.global_position).y
	var collision_point_height := (down_check_result.get_collision_point() - actor.global_position).y
	if (
			measured_height > step_height
			or measured_height > test_step_height
			or (measured_height <= MIN_STEP_HEIGHT and collision_point_height <= MIN_STEP_HEIGHT)
			or collision_point_height > step_height
			or collision_point_height > test_step_height
	):
		return false

	stairs_ahead_ray_cast.global_position = down_check_result.get_collision_point() + Vector3(0, step_height, 0) + expected_move_motion.normalized() * 0.1
	stairs_ahead_ray_cast.force_raycast_update()
	if not stairs_ahead_ray_cast.is_colliding() or _is_surface_too_steep(stairs_ahead_ray_cast.get_collision_normal()):
		return false

	actor.global_position = top_of_step
	actor.apply_floor_snap()
	_snapped_to_stairs_last_frame = true
	_apply_smooth_step(measured_height)
	return true


func _snap_down_to_stairs_check() -> void:
	var did_snap := false
	var floor_below := stairs_below_ray_cast.is_colliding() and not _is_surface_too_steep(stairs_below_ray_cast.get_collision_normal())

	if not actor.is_on_floor() and actor.velocity.y <= 0 and (_was_on_floor_last_frame or _snapped_to_stairs_last_frame) and floor_below:
		var body_test_result := PhysicsTestMotionResult3D.new()
		if _run_body_test_motion(actor.global_transform, Vector3(0, -step_height, 0), body_test_result):
			var translate_y := body_test_result.get_travel().y
			actor.position.y += translate_y
			actor.apply_floor_snap()
			did_snap = true
			_apply_smooth_step(translate_y)

	_snapped_to_stairs_last_frame = did_snap


func _is_surface_too_steep(normal: Vector3) -> bool:
	return normal.angle_to(Vector3.UP) > actor.floor_max_angle


func _run_body_test_motion(from: Transform3D, motion: Vector3, result: PhysicsTestMotionResult3D = null) -> bool:
	if not result:
		result = PhysicsTestMotionResult3D.new()

	var params := PhysicsTestMotionParameters3D.new()
	params.from = from
	params.motion = motion

	return PhysicsServer3D.body_test_motion(actor.get_rid(), params, result)


@warning_ignore("unused_parameter")
func _apply_smooth_step(height_change: float) -> void:
	pass
