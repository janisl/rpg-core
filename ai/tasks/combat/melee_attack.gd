extends BTAction

@export var attack_duration := 1.0
@export var melee_damage := 1.0
@export var timer_var: StringName
@export var target_var: StringName


func _enter() -> void:
	var npc := agent as Npc
	blackboard.set_var(timer_var, attack_duration)
	npc.set_upper_body_attack()
	AudioManager.play_sound_3d(npc.sounds.attack_sound, npc.global_position + Vector3(0, 1, 0))
	_deal_damage()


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


func _deal_damage() -> void:
	var npc := agent as Npc
	var target: Actor = blackboard.get_var(target_var)
	if not target:
		return
	var target_health_attribute := target.get_node_or_null("HealthAttribute") as HealthAttribute
	if not target_health_attribute:
		return

	var hit_info := HitInfo.new(melee_damage)
	hit_info.source = npc
	hit_info.source_position = npc.global_position
	hit_info.impact_position = npc.global_position + Vector3(0, 1, 0)
	hit_info.direction = npc.global_position.direction_to(target.global_position)
	target_health_attribute.take_damage(hit_info)

	AudioManager.play_sound_3d(npc.sounds.melee_impact_sound, hit_info.impact_position)
