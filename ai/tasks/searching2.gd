extends BTAction


func _enter() -> void:
	var npc := agent as Npc
	npc.set_navigation_target(npc.broken_los_point, Npc.TargetType.SEARCH1)


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	if npc.nav_agent.is_target_reached():
		return SUCCESS
	if not npc.nav_agent.is_target_reachable():
		return FAILURE
	npc.move_npc_to_next_position(delta)
	return RUNNING
