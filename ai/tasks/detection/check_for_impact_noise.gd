extends BTAction

@export var target_var: StringName
@export var need_to_check_var: StringName


func _tick(_delta: float) -> Status:
	var npc := agent as Npc
	if not npc.hearing_detection.impact_noise:
		return FAILURE

	blackboard.set_var(target_var, npc.hearing_detection.impact_noise.global_position)
	blackboard.set_var(need_to_check_var, true)
	return SUCCESS
