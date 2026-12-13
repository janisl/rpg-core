extends BTAction

@export var patrol_point_wait_time := 3.0
@export var timer_var: StringName


func _enter() -> void:
	blackboard.set_var(timer_var, patrol_point_wait_time)


func _tick(delta: float) -> Status:
	var timer: float = blackboard.get_var(timer_var, 0.0)
	timer -= delta
	if timer <= 0.0:
		blackboard.set_var(timer_var, 0.0)
		return SUCCESS

	blackboard.set_var(timer_var, timer)
	var npc := agent as Npc
	npc.stop_moving(delta)
	return RUNNING
