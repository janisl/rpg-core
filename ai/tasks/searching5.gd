extends BTAction

@export var end_search_after_second_point := 3.0


func _enter() -> void:
	var npc := agent as Npc
	npc.search_second_wait_timer = end_search_after_second_point


func _exit() -> void:
	var npc := agent as Npc
	npc.search_second_wait_timer = 0.0


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	if npc.search_second_wait_timer > 0:
		npc.search_second_wait_timer -= delta
		if npc.search_second_wait_timer <= 0.0:
			npc.search_second_wait_timer = 0.0
			return SUCCESS

	npc.stop_moving(delta)
	return RUNNING
