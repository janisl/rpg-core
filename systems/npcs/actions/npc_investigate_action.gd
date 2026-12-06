class_name NpcInvestigateAction
extends Node

enum Result { RUNNING, FOUND, NOTHING }

var _started: bool

@onready var npc: Npc = $".."


func save_state() -> Dictionary:
	var state := Dictionary()
	state[&"started"] = _started
	return state


func load_state(state: Dictionary) -> void:
	_started = state.get(&"started", false)


func start() -> void:
	if _started:
		return
	_started = true
	npc.set_upper_body_raised_weapon()
	npc.set_navigation_target(npc.investigate_target, Npc.TargetType.INVESTIGATE)


func stop() -> void:
	_started = false


func physics_process(delta: float) -> Result:
	npc.move_npc_to_next_position(delta)

	if npc.sight_detection.current_suspicion <= 0 and npc.hearing_detection.current_suspicion <= 0:
		return Result.NOTHING
	else:
		return Result.RUNNING
