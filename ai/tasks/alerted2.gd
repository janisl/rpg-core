extends BTAction


func _enter() -> void:
	var npc := agent as Npc
	npc.set_navigation_target(npc.alert_target, Npc.TargetType.ALERT)


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	if npc.nav_agent.is_target_reached() or not npc.nav_agent.is_target_reachable():
		return SUCCESS
	npc.move_npc_to_next_position(delta)
	return RUNNING
