@tool
extends BTAction

enum UpperBodyPosture {
	NEUTRAL,
	RAISED_WEAPON,
	ATTACK,
}

@export var posture: UpperBodyPosture


func _generate_name() -> String:
	return "SetUpperBody " + UpperBodyPosture.find_key(posture)


func _tick(_delta: float) -> Status:
	var npc := agent as Npc
	match posture:
		UpperBodyPosture.NEUTRAL:
			npc.set_upper_body_neutral()
		UpperBodyPosture.RAISED_WEAPON:
			npc.set_upper_body_raised_weapon()
		UpperBodyPosture.ATTACK:
			npc.set_upper_body_attack()
	return SUCCESS
