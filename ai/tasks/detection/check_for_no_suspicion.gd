extends BTAction


func _tick(_delta: float) -> Status:
	var npc := agent as Npc
	if npc.sight_detection.current_suspicion <= 0 and npc.hearing_detection.current_suspicion <= 0:
		return SUCCESS
	else:
		return FAILURE
