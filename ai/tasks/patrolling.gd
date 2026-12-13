extends BTAction

@export var patrol_point_var: StringName


func _enter() -> void:
	var npc := agent as Npc
	npc.set_navigation_target(blackboard.get_var(patrol_point_var), Npc.TargetType.IDLE)


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	if not npc.nav_agent.is_target_reachable():
		return FAILURE

	if npc.nav_agent.is_navigation_finished():
		return SUCCESS

	npc.move_npc_to_next_position(delta)
	return RUNNING
