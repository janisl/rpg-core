extends BTAction


func _tick(_delta: float) -> Status:
	var npc := agent as Npc
	npc.stop_moving()
	return SUCCESS
