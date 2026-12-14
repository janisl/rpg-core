extends BTAction

@export var attack_duration := 1.0
@export var timer_var: StringName
@export var target_var: StringName


func _enter() -> void:
	var npc := agent as Npc
	blackboard.set_var(timer_var, attack_duration)
	npc.set_upper_body_attack()
	AudioManager.play_sound_3d(npc.sounds.attack_sound, npc.global_position)
	npc.attack_impact_zone.set_collision(true)


func _exit() -> void:
	var npc := agent as Npc
	npc.attack_impact_zone.set_collision(false)


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	npc.stop_moving(delta)
	var target: Actor = blackboard.get_var(target_var)
	if target:
		npc.face_direction(target.global_position)

	var timer: float = blackboard.get_var(timer_var, 0.0)
	if timer <= 0:
		return SUCCESS
	else:
		blackboard.set_var(timer_var, timer - delta)
		return RUNNING
