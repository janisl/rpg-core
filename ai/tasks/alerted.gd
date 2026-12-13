extends BTAction

@export var initial_shock_time := 1.5
@export var wait_time_once_reached := 5.0


func _enter() -> void:
	var npc := agent as Npc
	npc.alerted_shock_timer = initial_shock_time


func _exit() -> void:
	var npc := agent as Npc
	npc.alerted_shock_timer = 0.0
	npc.alerted_give_up_timer = 0.0


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	if npc.alerted_shock_timer > 0:
		npc.alerted_shock_timer -= delta
		if npc.alerted_shock_timer <= 0.0:
			npc.alerted_shock_timer = 0.0
			_start_moving()
	if npc.alerted_give_up_timer > 0:
		npc.alerted_give_up_timer -= delta
		if npc.alerted_give_up_timer <= 0.0:
			npc.alerted_give_up_timer = 0.0
			return SUCCESS

	if npc.alerted_shock_timer > 0.0 or npc.alerted_give_up_timer > 0.0:
		npc.face_direction(npc.alert_target)

	if not npc.nav_agent.is_target_reached():
		npc.move_npc_to_next_position(delta)
	else:
		npc.stop_moving(delta)

	if npc.alerted_shock_timer <= 0.0 and (npc.nav_agent.is_target_reached() or not npc.nav_agent.is_target_reachable()) and npc.alerted_give_up_timer <= 0.0:
		npc.alerted_give_up_timer = wait_time_once_reached
	return RUNNING


func _start_moving() -> void:
	var npc := agent as Npc
	npc.set_navigation_target(npc.alert_target, Npc.TargetType.ALERT)
