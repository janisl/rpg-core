@tool
extends BTAction

@export var giveup_chase_time := 5.0
@export var face_target_while_waiting := true
@export var target_var: StringName
@export var timer_var: StringName


func _generate_name() -> String:
	return "MoveTowardsTarget %s" % LimboUtility.decorate_var(target_var)


func _exit() -> void:
	blackboard.set_var(timer_var, 0.0)


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	var target: Actor = blackboard.get_var(target_var)
	if not target:
		return FAILURE

	var timer: float = blackboard.get_var(timer_var, 0.0)
	if timer > 0:
		timer -= delta
		if timer <= 0.0:
			blackboard.set_var(timer_var, 0.0)
			return FAILURE

	npc.set_navigation_target(target.global_position, Npc.TargetType.CHASE)
	if timer > 0:
		npc.stop_moving(delta)

		if face_target_while_waiting:
			npc.face_direction(target.global_position)

		if npc.nav_agent.is_target_reachable():
			timer = 0.0
	else:
		npc.move_npc_to_next_position(delta)

		if not npc.nav_agent.is_target_reachable():
			timer = giveup_chase_time

	blackboard.set_var(timer_var, timer)
	return RUNNING
