@tool
extends BTAction

enum NpcSound {
	NONE,
	ALERTED,
	END_ALERT,
	INVESTIGATE,
	START_CHASE,
	ATTACK,
	SEARCHING,
	CAN_SEE_TARGET,
	END_SEARCH,
}

@export var sound: NpcSound


func _generate_name() -> String:
	return "PlaySound " + NpcSound.find_key(sound)


func _tick(_delta: float) -> Status:
	var npc := agent as Npc
	match sound:
		NpcSound.ALERTED:
			npc.play_sound(npc.sounds.alerted_sound)
		NpcSound.END_ALERT:
			npc.play_sound(npc.sounds.must_have_been_the_wind_sound)
		NpcSound.INVESTIGATE:
			npc.play_sound(npc.sounds.investigate_sound)
		NpcSound.START_CHASE:
			npc.play_sound(npc.sounds.start_chase_sound)
		NpcSound.ATTACK:
			npc.play_sound(npc.sounds.attack_sound)
		NpcSound.SEARCHING:
			npc.play_sound(npc.sounds.searching_sound)
		NpcSound.CAN_SEE_TARGET:
			npc.play_sound(npc.sounds.i_see_you_sound)
		NpcSound.END_SEARCH:
			npc.play_sound(npc.sounds.end_search_sound)
	return SUCCESS
