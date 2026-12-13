extends BTAction

@export var wait_at_first_point := 5.0
@export var end_search_after_second_point := 3.0
@export var end_search_if_stuck_for := 10.0


func _enter() -> void:
	var npc := agent as Npc
	npc.nav_agent.target_reached.connect(_on_reached_target)
	npc.set_navigation_target(npc.broken_los_point, Npc.TargetType.SEARCH1)


func _exit() -> void:
	var npc := agent as Npc
	npc.nav_agent.target_reached.disconnect(_on_reached_target)

	npc.search_first_wait_timer = 0.0
	npc.search_second_wait_timer = 0.0
	npc.search_stuck_timer = 0.0


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	if npc.search_first_wait_timer > 0:
		npc.search_first_wait_timer -= delta
		if npc.search_first_wait_timer <= 0.0:
			npc.search_first_wait_timer = 0.0
			_search_next_point()
	if npc.search_second_wait_timer > 0:
		npc.search_second_wait_timer -= delta
		if npc.search_second_wait_timer <= 0.0:
			npc.search_second_wait_timer = 0.0
			return FAILURE
	if npc.search_stuck_timer > 0:
		npc.search_stuck_timer -= delta
		if npc.search_stuck_timer <= 0.0:
			npc.search_stuck_timer = 0.0
			return FAILURE

	if npc.nav_agent.is_target_reached():
		npc.stop_moving(delta)
	else:
		npc.move_npc_to_next_position(delta)

		if not npc.nav_agent.is_target_reachable() and npc.search_stuck_timer <= 0.0:
			npc.search_stuck_timer = end_search_if_stuck_for
	return RUNNING


func _on_reached_target() -> void:
	var npc := agent as Npc
	if npc.need_to_check_broken_los_point:
		npc.need_to_check_broken_los_point = false
		npc.search_first_wait_timer = wait_at_first_point
	elif npc.need_to_check_last_known_target_point:
		npc.need_to_check_last_known_target_point = false
		npc.search_second_wait_timer = end_search_after_second_point


func _search_next_point() -> void:
	var npc := agent as Npc
	npc.set_navigation_target(npc.last_known_target_point, Npc.TargetType.SEARCH2)
