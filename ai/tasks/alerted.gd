extends BTAction


func _enter() -> void:
	agent.alerted_action.start()


func _exit() -> void:
	agent.alerted_action.stop()


func _tick(delta: float) -> Status:
	if agent.alerted_action.physics_process(delta):
		return SUCCESS
	return RUNNING
