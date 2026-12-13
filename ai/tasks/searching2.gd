extends BTAction

@export var end_search_if_stuck_for := 10.0


func _enter() -> void:
	var npc := agent as Npc
	npc.set_navigation_target(npc.broken_los_point, Npc.TargetType.SEARCH1)


func _exit() -> void:
	var npc := agent as Npc
	npc.search_stuck_timer = 0.0


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	if npc.search_stuck_timer > 0:
		npc.search_stuck_timer -= delta
		if npc.search_stuck_timer <= 0.0:
			npc.search_stuck_timer = 0.0
			return FAILURE

	if npc.nav_agent.is_target_reached():
		npc.need_to_check_broken_los_point = false
		return SUCCESS
	npc.move_npc_to_next_position(delta)

	if not npc.nav_agent.is_target_reachable():
		npc.stop_moving(delta)
		if npc.search_stuck_timer <= 0.0:
			npc.search_stuck_timer = end_search_if_stuck_for
	return RUNNING
