extends BTAction


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	npc.stop_moving(delta)
	return SUCCESS
