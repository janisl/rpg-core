class_name NpcAttackAction
extends Node

@export var can_attack_while_moving := false

@export_group("Melee attack properties")
@export var attack_impact_zone: ImpactZone
@export var attack_duration := 1.0

@onready var npc: Npc = $".."


func start() -> void:
	npc.attack_count_down = attack_duration
	npc.attack_did_attack = false


func stop() -> void:
	attack_impact_zone.set_collision(false)


func physics_process(delta: float) -> bool:
	npc.stop_moving(delta)
	if npc.chase_target:
		npc.face_direction(npc.chase_target.global_position)

	if not npc.attack_did_attack and _can_attack_now():
		_attempt_attack()
		npc.attack_did_attack = true

	if npc.attack_count_down <= 0:
		return true
	else:
		npc.attack_count_down -= delta
		return false


func _can_attack_now() -> bool:
	if can_attack_while_moving or not npc.is_using_weapon():
		return true
	return npc.velocity.length_squared() == 0


func _attempt_attack() -> void:
	if not npc.is_using_weapon():
		npc.attack_count_down = attack_duration
		npc.set_upper_body_attack()
		_punch_attack()
	else:
		npc.attack_count_down = npc.get_weapon_attack_time()
		npc.do_weapon_attack()


func _punch_attack() -> void:
	AudioManager.play_sound_3d(npc.sounds.attack_sound, npc.global_position)

	attack_impact_zone.set_collision(true)
