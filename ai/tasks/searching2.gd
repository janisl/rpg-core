extends BTAction


func _enter() -> void:
	var npc := agent as Npc
	npc.set_navigation_target(npc.broken_los_point, Npc.TargetType.SEARCH1)


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	if npc.nav_agent.is_target_reached():
		npc.need_to_check_broken_los_point = false
		return SUCCESS
	npc.move_npc_to_next_position(delta)

	if not npc.nav_agent.is_target_reachable():
		return FAILURE
	return RUNNING
