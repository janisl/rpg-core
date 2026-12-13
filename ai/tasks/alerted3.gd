extends BTAction

@export var wait_time_once_reached := 5.0


func _enter() -> void:
	var npc := agent as Npc
	npc.alerted_give_up_timer = wait_time_once_reached


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	if npc.alerted_give_up_timer > 0:
		npc.alerted_give_up_timer -= delta
		if npc.alerted_give_up_timer <= 0.0:
			npc.alerted_give_up_timer = 0.0
			return SUCCESS

	npc.face_direction(npc.alert_target)
	npc.stop_moving(delta)
	return RUNNING
