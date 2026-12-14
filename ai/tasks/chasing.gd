extends BTAction

@export var target_melee_distance := 1.5
@export var target_ranged_distance_offset := 1.0
@export var giveup_chase_time := 5.0
@export var wait_after_broken_los_time := 3.0
@export var face_target_while_waiting := true


func _enter() -> void:
	var npc := agent as Npc
	if npc.chase_task_started:
		return
	npc.chase_task_started = true
	if not npc.has_valid_chase_target():
		return

	npc.head_turner.target_node = npc.chase_target.get_path()


func _exit() -> void:
	var npc := agent as Npc
	npc.chase_wait_timer = 0.0
	npc.chase_los_broken_timer = 0.0
	npc.chase_task_started = false


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	if not npc.has_valid_chase_target():
		return FAILURE

	if npc.chase_wait_timer > 0:
		npc.chase_wait_timer -= delta
		if npc.chase_wait_timer <= 0.0:
			npc.chase_wait_timer = 0.0
			return FAILURE
	if npc.chase_los_broken_timer > 0:
		npc.chase_los_broken_timer -= delta
		if npc.chase_los_broken_timer <= 0.0:
			npc.chase_los_broken_timer = 0.0
			return FAILURE

	var can_see_target := npc.sight_detection.check_los_to(npc.chase_target)
	if can_see_target:
		npc.head_turner.active = true
		npc.chase_los_broken_timer = 0.0

		var distance_to_target := npc.global_position.distance_to(npc.chase_target.global_position)
		var ranged_distance := _get_wieldable_range()
		if ranged_distance > 0 and distance_to_target <= ranged_distance - target_ranged_distance_offset:
			return SUCCESS
		elif distance_to_target <= target_melee_distance:
			return SUCCESS
	else:
		npc.head_turner.active = false
		if npc.chase_los_broken_timer <= 0.0 and npc.chase_wait_timer <= 0.0:
			npc.broken_los_point = npc.chase_target.global_position
			npc.need_to_check_broken_los_point = true
			npc.chase_los_broken_timer = wait_after_broken_los_time

	npc.set_navigation_target(npc.chase_target.global_position, Npc.TargetType.CHASE)
	if npc.chase_wait_timer > 0:
		npc.stop_moving(delta)

		if face_target_while_waiting:
			npc.face_direction(npc.chase_target.global_position)

		if npc.nav_agent.is_target_reachable():
			npc.chase_wait_timer = 0.0
	else:
		if not npc.nav_agent.is_target_reachable():
			npc.chase_wait_timer = giveup_chase_time

		npc.move_npc_to_next_position(delta)

	return RUNNING


func _get_wieldable_range() -> float:
	var npc := agent as Npc
	if npc.is_using_weapon():
		return npc.get_weapon_range()
	return 0
