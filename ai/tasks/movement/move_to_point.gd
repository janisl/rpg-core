@tool
extends BTAction

@export var point_var: StringName
@export var debug_target_type: Npc.TargetType
@export var fail_early_when_not_reachable: bool


func _generate_name() -> String:
	var ret := "MoveToPoint %s %s" % [ LimboUtility.decorate_var(point_var), Npc.TargetType.find_key(debug_target_type) ]
	if fail_early_when_not_reachable:
		ret += ", fail early when not reachable"
	return ret


func _enter() -> void:
	var npc := agent as Npc
	npc.set_navigation_target(blackboard.get_var(point_var), debug_target_type)


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	if fail_early_when_not_reachable and not npc.nav_agent.is_target_reachable():
		return FAILURE

	if npc.nav_agent.is_navigation_finished():
		return SUCCESS if npc.nav_agent.is_target_reached() else FAILURE

	npc.move_npc_to_next_position(delta)
	return RUNNING
