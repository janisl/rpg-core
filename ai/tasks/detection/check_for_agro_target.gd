extends BTAction

@export var target_var: StringName


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	npc.sight_detection.update_suspicion(delta, false)
	if not npc.sight_detection.is_aggro_to_target():
		return FAILURE

	npc.sight_detection.current_suspicion = npc.sight_detection.investigation_threshold
	blackboard.set_var(target_var, npc.sight_detection.detected_target)
	return SUCCESS
