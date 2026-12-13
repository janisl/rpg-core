extends BTAction

@export var wait_at_first_point := 5.0


func _enter() -> void:
	var npc := agent as Npc
	npc.search_first_wait_timer = wait_at_first_point


func _exit() -> void:
	var npc := agent as Npc
	npc.search_first_wait_timer = 0.0


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	if npc.search_first_wait_timer > 0:
		npc.search_first_wait_timer -= delta
		if npc.search_first_wait_timer <= 0.0:
			npc.search_first_wait_timer = 0.0
			return SUCCESS

	npc.stop_moving(delta)
	return RUNNING
