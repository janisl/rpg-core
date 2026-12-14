@tool
extends BTAction

@export var reacquire_time := 0.5
@export var timer_var: StringName
@export var target_var: StringName


func _generate_name() -> String:
	return "ReacquireTarget %s (%s)" % [ LimboUtility.decorate_var(target_var), LimboUtility.decorate_var(timer_var) ]


func _exit() -> void:
	blackboard.set_var(timer_var, 0.0)


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	var timer: float = blackboard.get_var(timer_var)
	if timer > 0:
		timer -= delta
		if timer <= 0.0:
			blackboard.set_var(timer_var, 0.0)
			return SUCCESS

	if npc.sight_detection.check_los_to(blackboard.get_var(target_var)):
		if timer <= 0.0:
			timer = reacquire_time
	else:
		timer = 0.0
	blackboard.set_var(timer_var, timer)
	return RUNNING
