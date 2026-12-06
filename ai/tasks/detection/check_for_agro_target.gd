extends BTAction

@export var target_var: StringName


func _tick(_delta: float) -> Status:
	var npc := agent as Npc
	if not npc.sight_detection.is_aggro_to_target():
		return FAILURE

	npc.sight_detection.current_suspicion = npc.sight_detection.investigation_threshold
	blackboard.set_var(target_var, npc.sight_detection.detected_target)
	return SUCCESS
