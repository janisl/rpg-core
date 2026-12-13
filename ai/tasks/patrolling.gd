extends BTAction

enum TravelStatus { RUNNING, WAITING }

@export var patrol_point_wait_time := 3.0


func _enter() -> void:
	var npc := agent as Npc
	if npc.patrol_started:
		return
	npc.patrol_started = true
	assert(npc.patrol_path, "Entered patrol state without patrol path")
	_resume_patrolling()


func _exit() -> void:
	var npc := agent as Npc
	npc.patrol_wait_timer = 0.0
	npc.patrol_started = false


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	if npc.patrol_wait_timer > 0:
		npc.patrol_wait_timer -= delta
		if npc.patrol_wait_timer <= 0.0:
			npc.patrol_wait_timer = 0.0
			_resume_patrolling()

	match npc.patrol_current_travel_status:
		TravelStatus.WAITING:
			npc.stop_moving(delta)
		TravelStatus.RUNNING:
			_running(delta)
	return RUNNING


func _running(delta: float) -> void:
	var npc := agent as Npc
	if not npc.nav_agent.is_target_reachable():
		npc.set_navigation_target(npc.patrol_path.starting_patrol_point.global_position, Npc.TargetType.IDLE)

	if npc.nav_agent.is_navigation_finished():
		_wait_at_patrol_point()
		return

	npc.move_npc_to_next_position(delta)


func _wait_at_patrol_point() -> void:
	var npc := agent as Npc
	npc.patrol_wait_timer = patrol_point_wait_time
	npc.patrol_current_travel_status = TravelStatus.WAITING


func _resume_patrolling() -> void:
	var npc := agent as Npc
	npc.set_navigation_target(npc.patrol_path.target_next_patrol_point().global_position, Npc.TargetType.IDLE)
	npc.patrol_current_travel_status = TravelStatus.RUNNING
