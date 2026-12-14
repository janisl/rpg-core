@tool
extends BTAction

@export var target_var: StringName
@export var need_to_check_var: StringName


func _generate_name() -> String:
	return "RememberLastReachablePath %s" % LimboUtility.decorate_output_var(target_var)


func _tick(_delta: float) -> Status:
	var npc := agent as Npc
	blackboard.set_var(target_var, npc.last_reachable_path)
	blackboard.set_var(need_to_check_var, true)
	npc.sight_detection.current_suspicion -= npc.sight_detection.aggro_threshold / 4
	return SUCCESS
