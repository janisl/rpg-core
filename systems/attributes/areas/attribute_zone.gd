class_name AttributeZone
extends Area3D

@export var is_active: bool = true
@export var attribute_type: BaseAttribute.AttributeType
@export var increase_attribute: bool
@export_range(0.0, 10.0, 0.01, "or_greater") var effect_amount: float = 5.0
@export_range(0.0, 10.0, 0.01, "or_greater") var effect_delay: float = 2.0
@export var skip_delay_on_zone_enter: bool = true
@export var hint_message: String
@export_range(0, 10, 1, "or_greater") var hint_rate: int = 5

var _is_within_zone: bool
var _player: Player
var _delay_time: float
var _hint_count: int
var _hint_delay_time: float


func _ready() -> void:
	add_to_group("persist")


func save_state() -> Dictionary:
	return {
		&"is_active" : is_active,
	}


func load_state(state: Dictionary) -> void:
	is_active = state.get(&"is_active", false)
	monitoring = is_active


func _process(delta: float) -> void:
	if effect_amount == 0.0 or !is_active:
		return
	if not _is_within_zone:
		return

	_delay_time -= delta
	if _delay_time > 0:
		return
	_delay_time = effect_delay

	var amount := effect_amount if effect_delay > 0 else effect_amount * delta
	if increase_attribute:
		_player.increase_attribute(attribute_type, amount, BaseAttribute.ValueType.CURRENT)
	else:
		_player.decrease_attribute(attribute_type, amount)

	if hint_message != "" and hint_rate > 0:
		if effect_delay > 0:
			_hint_count += 1
			if _hint_count >= hint_rate:
				_hint_count = 0
				EventBus.show_notification.emit(hint_message)
		else:
			_hint_delay_time -= delta
			if _hint_delay_time <= 0:
				_hint_delay_time = hint_rate
				EventBus.show_notification.emit(hint_message)


func interact(__player: Player) -> void:
	if is_active:
		monitoring = false
		is_active = false
	else:
		monitoring = true
		is_active = true


func _on_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	_player = body
	if effect_amount > 0 and hint_message != "":
		EventBus.show_notification.emit(hint_message)
	_is_within_zone = true
	_delay_time = 0.0 if skip_delay_on_zone_enter else effect_delay
	_hint_delay_time = hint_rate
	_hint_count = 0


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		_is_within_zone = false
