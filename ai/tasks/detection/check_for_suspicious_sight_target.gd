extends BTAction

@export var target_var: StringName
@export var need_to_check_var: StringName


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	npc.sight_detection.update_suspicion(delta, true)
	if not npc.sight_detection.is_suspicious_of_target():
		return FAILURE

	blackboard.set_var(target_var, npc.sight_detection.detected_target.global_position)
	blackboard.set_var(need_to_check_var, true)
	return SUCCESS
