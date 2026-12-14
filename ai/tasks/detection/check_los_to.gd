@tool
extends BTAction

@export var target_var: StringName
@export var result_var: StringName


func _generate_name() -> String:
	return "CheckLosTo %s %s" % [ LimboUtility.decorate_var(target_var), LimboUtility.decorate_output_var(result_var) ]


func _tick(_delta: float) -> Status:
	var npc := agent as Npc
	blackboard.set_var(result_var, npc.sight_detection.check_los_to(blackboard.get_var(target_var)))
	return SUCCESS
