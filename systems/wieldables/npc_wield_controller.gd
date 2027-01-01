class_name NpcWieldController
extends Node3D

enum State {
	NONE,
	EQUIPPING,
	UNEQUIPPING,
	IDLE,
	PRE_FIRE,
	FIRE,
	RELOAD,
	EMPTY,
}

var state: State

var _weapon_data: WeaponData
var _weapon: Weapon
var _weapon_third_person: ThirdPersonWieldable

var _fire_down: bool
var _start_fire_requested: bool
var _stop_fire_requested: bool

@onready var npc: SimpleEnemy = $".."


func _ready() -> void:
	add_to_group("persist_component")


func _physics_process(_delta: float) -> void:
	if not _weapon:
		return

	if _start_fire_requested:
		_start_fire_requested = false
		_fire_down = true
	elif _stop_fire_requested:
		_stop_fire_requested = false
		_fire_down = false

	var from_position := npc.head.global_position
	var forward_direction := -npc.global_basis.z
	if npc.chase_target:
		forward_direction = from_position.direction_to(npc.chase_target.head.global_position)
	_weapon.update(from_position, forward_direction, _fire_down, false, false, false)


func save_state() -> Dictionary:
	return {
		&"weapon_equiped": _weapon_third_person && _weapon_third_person.visible,
		&"state": state,
		&"fire_down": _fire_down,
		&"start_fire_requested": _start_fire_requested,
		&"stop_fire_requested": _stop_fire_requested,
	}


func load_state(saved_state: Dictionary) -> void:
	if _weapon_third_person:
		_weapon_third_person.visible = saved_state.get(&"weapon_equiped", false)
	state = saved_state.get(&"state", State.NONE)
	_fire_down = saved_state.get(&"fire_down", false)
	_start_fire_requested = saved_state.get(&"start_fire_requested", false)
	_stop_fire_requested = saved_state.get(&"stop_fire_requested", false)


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


func start_fire() -> void:
	if _stop_fire_requested:
		_stop_fire_requested = false
		return
	_start_fire_requested = true


func stop_fire() -> void:
	if _start_fire_requested:
		_start_fire_requested = false
		return
	_stop_fire_requested = true


func _spawn_weapon() -> void:
	if not npc.weapon_stack:
		return

	_weapon_data = npc.weapon_stack.item
	_weapon = _weapon_data.controller_scene.instantiate()
	add_child(_weapon)
	_weapon.initialize(npc, null, npc.weapon_stack)
	_weapon.equip_started.connect(_on_equip_started)
	_weapon.unequip_started.connect(_on_unequip_started)
	_weapon.idle_started.connect(_on_idle_started)
	_weapon.primary_action_prepare_started.connect(_on_primary_action_prepare_started)
	_weapon.primary_action_started.connect(_on_primary_action_started)
	_weapon.reload_started.connect(_on_reload_started)
	_weapon.empty_started.connect(_on_empty_started)

	_weapon_third_person = _weapon_data.third_person_scene.instantiate()
	npc.rig.attach_to_hand(_weapon_third_person)
	_weapon_third_person.initialize(_weapon, 1)
	_weapon_third_person.hide()


func _on_equip_started() -> void:
	state = State.EQUIPPING


func _on_unequip_started() -> void:
	state = State.UNEQUIPPING


func _on_idle_started() -> void:
	state = State.IDLE


func _on_primary_action_prepare_started() -> void:
	state = State.PRE_FIRE


func _on_primary_action_started() -> void:
	state = State.FIRE


func _on_reload_started() -> void:
	state = State.RELOAD


func _on_empty_started() -> void:
	state = State.EMPTY
