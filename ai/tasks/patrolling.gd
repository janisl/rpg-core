extends BTAction

enum TravelStatus { RUNNING, WAITING }

@export var patrol_point_var: StringName
@export var patrol_point_wait_time := 3.0


func _enter() -> void:
	var npc := agent as Npc
	assert(npc.patrol_path, "Entered patrol state without patrol path")
	npc.set_navigation_target(blackboard.get_var(patrol_point_var), Npc.TargetType.IDLE)
	npc.patrol_current_travel_status = TravelStatus.RUNNING


func _exit() -> void:
	var npc := agent as Npc
	npc.patrol_wait_timer = 0.0


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	if npc.patrol_wait_timer > 0:
		npc.patrol_wait_timer -= delta
		if npc.patrol_wait_timer <= 0.0:
			npc.patrol_wait_timer = 0.0
			return SUCCESS

	match npc.patrol_current_travel_status:
		TravelStatus.WAITING:
			npc.stop_moving(delta)
		TravelStatus.RUNNING:
			if not npc.nav_agent.is_target_reachable():
				return FAILURE

			if npc.nav_agent.is_navigation_finished():
				_wait_at_patrol_point()
			else:
				npc.move_npc_to_next_position(delta)
	return RUNNING


func _wait_at_patrol_point() -> void:
	var npc := agent as Npc
	npc.patrol_wait_timer = patrol_point_wait_time
	npc.patrol_current_travel_status = TravelStatus.WAITING
