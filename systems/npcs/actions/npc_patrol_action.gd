class_name NpcPatrolAction
extends Node

enum TravelStatus { RUNNING, WAITING }

@export var patrol_point_wait_time := 3.0

var _started: bool
var _current_travel_status: TravelStatus

@onready var npc: Npc = $".."


func save_state() -> Dictionary:
	var state := Dictionary()
	state[&"started"] = _started
	state[&"current_travel_status"] = _current_travel_status
	return state


func load_state(state: Dictionary) -> void:
	_started = state.get(&"started", false)
	_current_travel_status = state.get(&"current_travel_status", TravelStatus.RUNNING)


func start() -> void:
	if _started:
		return
	_started = true
	assert(npc.patrol_path, "Entered patrol state without patrol path")
	_resume_patrolling()


func stop() -> void:
	npc.patrol_wait_timer = 0.0
	_started = false


func physics_process(delta: float) -> void:
	if npc.patrol_wait_timer > 0:
		npc.patrol_wait_timer -= delta
		if npc.patrol_wait_timer <= 0.0:
			npc.patrol_wait_timer = 0.0
			_resume_patrolling()

	match _current_travel_status:
		TravelStatus.WAITING:
			npc.stop_moving(delta)
		TravelStatus.RUNNING:
			_running(delta)


func _running(delta: float) -> void:
	if not npc.nav_agent.is_target_reachable():
		npc.set_navigation_target(npc.patrol_path.starting_patrol_point.global_position, Npc.TargetType.IDLE)

	if npc.nav_agent.is_navigation_finished():
		_wait_at_patrol_point()
		return

	npc.move_npc_to_next_position(delta)


func _wait_at_patrol_point() -> void:
	npc.patrol_wait_timer = patrol_point_wait_time
	_current_travel_status = TravelStatus.WAITING


func _resume_patrolling() -> void:
	npc.set_navigation_target(npc.patrol_path.target_next_patrol_point().global_position, Npc.TargetType.IDLE)
	_current_travel_status = TravelStatus.RUNNING
