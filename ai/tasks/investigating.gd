extends BTAction


func _enter() -> void:
	agent.investigate_action.start()


func _exit() -> void:
	agent.investigate_action.stop()


func _tick(delta: float) -> Status:
	agent.investigate_action.physics_process(delta)
	return RUNNING
