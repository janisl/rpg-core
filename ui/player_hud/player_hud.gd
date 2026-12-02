class_name PlayerHud
extends Control

const ITEM_SLOT_CONTROL = preload("uid://d3nmme6bfak14")
const ATTRIBUTE_CONTROL = preload("uid://dvyghe0kgmbqf")
const INTERACTION_CONTROL = preload("uid://4f6rvd4vlm08")
const NOTIFICATION_ITEM = preload("uid://h8tiw6y8mxk")
const OBJECT_NAME_CONTROL = preload("uid://c4twshu73fcms")

@onready var ammo_label: Label = $AmmoLabel
@onready var attributes_container: VBoxContainer = $AttributesContainer
@onready var water_ripple_overlay: TextureRect = $WaterRippleOverlay
@onready var interaction_container: VBoxContainer = $InteractionContainer
@onready var notifications_container: VBoxContainer = $NotificationsContainer
@onready var damage_flash_rect: TextureRect = $DamageFlashRect

var _player: Player
var _wieldable: Wieldable
var _damage_flash: float


func _ready() -> void:
	EventBus.show_notification.connect(_on_show_notification)


func _process(delta: float) -> void:
	var a := 0.0
	if _damage_flash:
		a = minf(_damage_flash, 1.0)
		_damage_flash = maxf(_damage_flash - delta, 0.0)
	damage_flash_rect.modulate.a = a


func connect_to_player(player: Player) -> void:
	_player = player
	_damage_flash = 0

	_player.inventory.changed.connect(_on_inventory_changed)
	_player.wield_controller.wieldable_changed.connect(_on_wieldable_changed)
	_player.interaction_controller.interactive_object_detected.connect(_on_interactive_object_detected)
	_player.interaction_controller.nothing_detected.connect(_on_nothing_detected)
	_player.carry_controller.started_carrying.connect(_set_drop_prompt)
	_player.liquid_level_changed.connect(_on_liquid_level_changed)
	_player.health_attribute.damage_taken.connect(_on_damage_taken)

	interaction_container.visible = false

	for c in attributes_container.get_children():
		c.queue_free()
	for attribute: BaseAttribute in _player.player_attributes.values():
		var control := ATTRIBUTE_CONTROL.instantiate() as AttributeControl
		attributes_container.add_child(control)
		control.initialize(attribute)

	visible = true


func _on_liquid_level_changed() -> void:
	water_ripple_overlay.visible = _player.liquid_level >= Actor.LiquidLevel.EYES


func _on_inventory_changed() -> void:
	_update_ammo_label()


func _on_wieldable_changed() -> void:
	if _wieldable:
		_wieldable.data_changed.disconnect(_on_wieldable_data_changed)

	_wieldable = _player.wield_controller.wieldable
	_update_ammo_label()

	if _wieldable:
		_wieldable.data_changed.connect(_on_wieldable_data_changed)


func _on_wieldable_data_changed() -> void:
	_update_ammo_label()


func _update_ammo_label() -> void:
	var weapon := _player.wield_controller.current_item_stack
	if not weapon or weapon.item is not WeaponData:
		ammo_label.visible = false
		return

	ammo_label.visible = true
	var weapon_data := weapon.item as WeaponData

	if _player.wield_controller.wieldable is ThrowableWeapon:
		var available := _player.inventory.get_available_amount(weapon_data)
		ammo_label.text = "%d %s" % [available, tr(weapon_data.display_name)]
		return

	if weapon_data.ammo_types.is_empty():
		ammo_label.visible = false
		return

	var magazine: int = weapon.metadata.get(Weapon.MAGAZINE_KEY, 0)
	var index: int = weapon.metadata.get(Weapon.SELECTED_AMMO_KEY, 0)
	var selected := weapon_data.ammo_types[index]
	var reserve := _player.inventory.get_available_amount(selected)
	ammo_label.text = tr("%d / %d %s") % [magazine, reserve, tr(selected.display_name)]


func _on_interactive_object_detected(nodes: Array[Node]) -> void:
	_clear_interaction_prompts()

	if nodes.size() < 1:
		return

	var interactive_object := nodes[0].get_parent()
	while interactive_object and &"display_name" not in interactive_object:
		interactive_object = interactive_object.get_parent()
	if interactive_object:
		var display_name: String = interactive_object.display_name
		if display_name:
			var instanced_object_name : ObjectNameControl = OBJECT_NAME_CONTROL.instantiate()
			interaction_container.add_child(instanced_object_name)
			instanced_object_name.set_object_name(display_name)

	for node: InteractionComponent in nodes:
		node.update_disabled_state(_player)
	for node: InteractionComponent in nodes:
		if node.is_disabled:
			continue
		if node.attribute_check == InteractionComponent.AttributeCheck.HIDE_INTERACTION and !node.check_attribute(_player):
			continue

		var control := INTERACTION_CONTROL.instantiate() as InteractionControl
		interaction_container.add_child(control)
		control.initialize(node)

	interaction_container.visible = true


func _on_nothing_detected() -> void:
	_clear_interaction_prompts()
	interaction_container.visible = false


func _set_drop_prompt(carrying_node: CarryInteraction) -> void:
	_clear_interaction_prompts()

	var carry_parent := carrying_node.get_parent()
	if carry_parent:
		var nodes := carry_parent.find_children("", "InteractionComponent", true)
		for node: InteractionComponent in nodes:
			node.update_disabled_state(_player)
		for node: InteractionComponent in nodes:
			if node.is_disabled:
				continue
			if node is PickupInteraction or node is ExtendedPickupInteraction:
				var take_prompt := INTERACTION_CONTROL.instantiate() as InteractionControl
				interaction_container.add_child(take_prompt)
				take_prompt.set_prompt(node.interaction_text, node.input_map_action)

	var drop_prompt := INTERACTION_CONTROL.instantiate() as InteractionControl
	interaction_container.add_child(drop_prompt)
	drop_prompt.set_prompt("INTERACT Drop", carrying_node.input_map_action)

	var throw_prompt := INTERACTION_CONTROL.instantiate() as InteractionControl
	interaction_container.add_child(throw_prompt)
	throw_prompt.set_prompt("INTERACT Throw", "primary_action")

	if carrying_node.enable_manual_rotating:
		var rotate_prompt := INTERACTION_CONTROL.instantiate() as InteractionControl
		interaction_container.add_child(rotate_prompt)
		rotate_prompt.set_prompt("INTERACT Rotate", "secondary_action")


func _clear_interaction_prompts() -> void:
	for n in interaction_container.get_children():
		n.queue_free()


func _on_show_notification(text: String) -> void:
	var item := NOTIFICATION_ITEM.instantiate()
	notifications_container.add_child(item)
	item.text = text


func _on_damage_taken(hit_info: HitInfo) -> void:
	_damage_flash = minf(_damage_flash + hit_info.actual_damage / 20.0, 3.0)
