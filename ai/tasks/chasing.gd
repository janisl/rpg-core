extends BTAction

enum ChaseStatus { CHASING, CAUGHT, WAITING, LOST }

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

	npc.set_running_speed()
	npc.current_chase_status = ChaseStatus.CHASING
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
			_stop_chasing()
	if npc.chase_los_broken_timer > 0:
		npc.chase_los_broken_timer -= delta
		if npc.chase_los_broken_timer <= 0.0:
			npc.chase_los_broken_timer = 0.0
			_target_los_lost()

	var can_see_target := npc.sight_detection.check_los_to(npc.chase_target)
	if can_see_target:
		npc.head_turner.active = true
		npc.chase_los_broken_timer = 0.0

		var distance_to_target := npc.global_position.distance_to(npc.chase_target.global_position)
		var ranged_distance := _get_wieldable_range()
		if ranged_distance > 0 and distance_to_target <= ranged_distance - target_ranged_distance_offset:
			npc.current_chase_status = ChaseStatus.CAUGHT
		elif distance_to_target <= target_melee_distance:
			npc.current_chase_status = ChaseStatus.CAUGHT
	else:
		npc.head_turner.active = false
		if npc.chase_los_broken_timer <= 0.0 and npc.chase_wait_timer <= 0.0:
			npc.broken_los_point = npc.chase_target.global_position
			npc.need_to_check_broken_los_point = true
			npc.chase_los_broken_timer = wait_after_broken_los_time

	match npc.current_chase_status:
		ChaseStatus.CHASING:
			_running(delta)

		ChaseStatus.WAITING:
			npc.stop_moving(delta)

			if face_target_while_waiting:
				npc.face_direction(npc.chase_target.global_position)

			npc.set_navigation_target(npc.chase_target.global_position, Npc.TargetType.CHASE)
			if npc.nav_agent.is_target_reachable():
				npc.chase_wait_timer = 0.0
				npc.current_chase_status = ChaseStatus.CHASING

		ChaseStatus.LOST:
			npc.remember_lost_target()
			return FAILURE

		ChaseStatus.CAUGHT:
			return SUCCESS

	return RUNNING


func _running(delta: float) -> void:
	var npc := agent as Npc
	npc.set_navigation_target(npc.chase_target.global_position, Npc.TargetType.CHASE)

	if not npc.nav_agent.is_target_reachable():
		_start_waiting()

	npc.move_npc_to_next_position(delta)


func _get_wieldable_range() -> float:
	var npc := agent as Npc
	if npc.is_using_weapon():
		return npc.get_weapon_range()
	return 0


func _start_waiting() -> void:
	var npc := agent as Npc
	npc.current_chase_status = ChaseStatus.WAITING
	npc.chase_wait_timer = giveup_chase_time


func _stop_chasing() -> void:
	var npc := agent as Npc
	npc.current_chase_status = ChaseStatus.LOST


func _target_los_lost() -> void:
	var npc := agent as Npc
	npc.current_chase_status = ChaseStatus.LOST
