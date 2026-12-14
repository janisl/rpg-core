@tool
extends BTAction

enum MovementSpeed {
	WALKING,
	RUNNING,
}

@export var speed: MovementSpeed


func _generate_name() -> String:
	return "SetMovementSpeed " + MovementSpeed.find_key(speed)


func _tick(_delta: float) -> Status:
	var npc := agent as Npc
	match speed:
		MovementSpeed.WALKING:
			npc.set_walking_speed()
		MovementSpeed.RUNNING:
			npc.set_running_speed()
	return SUCCESS
