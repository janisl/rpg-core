extends BTAction

@export var reacquire_time := 0.5


func _enter() -> void:
	var npc := agent as Npc
	if npc.search_started:
		return
	npc.search_started = true

	npc.set_walking_speed()


func _exit() -> void:
	var npc := agent as Npc

	npc.search_reacquire_timer = 0.0

	npc.search_started = false


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	if npc.search_reacquire_timer > 0:
		npc.search_reacquire_timer -= delta
		if npc.search_reacquire_timer <= 0.0:
			npc.search_reacquire_timer = 0.0
			return SUCCESS

	_sight_detection_check()
	return RUNNING


func _sight_detection_check() -> void:
	var npc := agent as Npc
	if npc.sight_detection.check_los_to(npc.chase_target):
		if npc.search_reacquire_timer <= 0.0:
			npc.search_reacquire_timer = reacquire_time
	else:
		npc.search_reacquire_timer = 0.0
