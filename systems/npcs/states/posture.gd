extends NpcStateProcessor

@export var animation_tree: AnimationTree


func _on_neutral_state_entered() -> void:
	_upper_body_travel("Neutral")
	npc.unequip_weapon()


func _on_raised_weapon_state_entered() -> void:
	if npc.is_using_weapon():
		npc.equip_weapon()
		_upper_body_travel("PistolReady")
	else:
		_upper_body_travel("RaisedFists")


func _upper_body_travel(state: String) -> void:
	var upper_body_state: AnimationNodeStateMachinePlayback = animation_tree.get("parameters/UpperBody/playback")
	if upper_body_state.get_current_node() != state:
		upper_body_state.travel(state)


func _on_attack_state_entered() -> void:
	animation_tree.set("parameters/UpperBody/RaisedFists/attack/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)


func _on_attack_state_physics_processing(_delta: float) -> void:
	var is_attack_active: bool = animation_tree.get("parameters/UpperBody/RaisedFists/attack/active")
	if !is_attack_active:
		state_chart.send_event("ubody_raise_weapon")


func _on_health_attribute_damage_taken(_hit_info: HitInfo) -> void:
	animation_tree.set("parameters/hurt/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
