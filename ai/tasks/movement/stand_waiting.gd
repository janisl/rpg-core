@tool
extends BTAction

@export var wait_time: float
@export var timer_var: StringName
@export var face_target_var: StringName


func _generate_name() -> String:
	var ret := "StandWaiting %f sec (%s)" % [ wait_time, LimboUtility.decorate_var(timer_var) ]
	if face_target_var:
		ret += " facing %s" % LimboUtility.decorate_var(face_target_var)
	return ret


func _enter() -> void:
	blackboard.set_var(timer_var, wait_time)


func _tick(delta: float) -> Status:
	var timer: float = blackboard.get_var(timer_var, 0.0)
	timer -= delta
	if timer <= 0.0:
		blackboard.set_var(timer_var, 0.0)
		return SUCCESS
	blackboard.set_var(timer_var, timer)

	var npc := agent as Npc
	if face_target_var:
		npc.face_direction(blackboard.get_var(face_target_var, Vector3.ZERO))
	npc.stop_moving(delta)
	return RUNNING
