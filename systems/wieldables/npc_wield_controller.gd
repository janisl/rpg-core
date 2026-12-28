class_name NpcWieldController
extends Node3D

var _weapon_data: WeaponData
var _weapon: Weapon
var _weapon_third_person: ThirdPersonWieldable

@onready var npc: SimpleEnemy = $".."


func _ready() -> void:
	add_to_group("persist_component")


func save_state() -> Dictionary:
	return {
		&"weapon_equiped": _weapon_third_person && _weapon_third_person.visible,
	}


func load_state(state: Dictionary) -> void:
	if _weapon_third_person:
		_weapon_third_person.visible = state.get(&"weapon_equiped", false)


func is_using_weapon() -> bool:
	return _weapon != null


func equip_weapon() -> void:
	if _weapon_third_person:
		_weapon_third_person.show()


func unequip_weapon() -> void:
	if _weapon_third_person:
		_weapon_third_person.hide()


func get_weapon_range() -> float:
	return _weapon_data.weapon_range


func get_weapon_attack_time() -> float:
	return _weapon.get_attack_time()


func do_weapon_attack() -> void:
	if not _can_attack_with_weapon():
		return

	var player_sight_collision_point := npc.sight_detection.player_sight_collision_point
	if player_sight_collision_point != Vector3.ZERO:
		var from_position := npc.head.global_position
		var forward_direction := from_position.direction_to(player_sight_collision_point)
		_weapon.update(from_position, forward_direction, false, false, false, false)
		_weapon.state_chart.send_event("onFiring")


func _spawn_weapon() -> void:
	if not npc.weapon_stack:
		return

	_weapon_data = npc.weapon_stack.item
	_weapon = _weapon_data.controller_scene.instantiate()
	add_child(_weapon)
	_weapon.initialize(npc, null, npc.weapon_stack)

	_weapon_third_person = _weapon_data.third_person_scene.instantiate()
	npc.rig.attach_to_hand(_weapon_third_person)
	_weapon_third_person.initialize(_weapon, 1)
	_weapon_third_person.hide()


func _can_attack_with_weapon() -> bool:
	if _weapon_data.weapon_range <= 0.0:
		return true
	return not _weapon._fire_rate_timer > 0
