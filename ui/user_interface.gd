extends CanvasLayer

@onready var player_hud: PlayerHud = $PlayerHud
@onready var in_game_screen: InGameScreen = $InGameScreen

var _current_in_game_screen: Control
var _current_screen_needs_mouse: bool


func _ready() -> void:
	EventBus.player_spawned.connect(_on_player_spawned)


func _input(event: InputEvent) -> void:
	if _current_in_game_screen && event.is_action_pressed("menu"):
		close_in_game_screen()
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if _current_in_game_screen:
		return

	if event.is_action_pressed("inventory"):
		if in_game_screen.visible:
			in_game_screen.hide_screen()
		else:
			in_game_screen.show_screen()


func show_in_game_screen(scene: PackedScene, needs_mouse: bool = true) -> Control:
	_current_in_game_screen = scene.instantiate()
	_current_screen_needs_mouse = needs_mouse
	add_child(_current_in_game_screen)
	EventBus.in_game_screen_shown.emit(_current_in_game_screen)
	if _current_screen_needs_mouse:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	return _current_in_game_screen


func close_in_game_screen() -> void:
	if not _current_in_game_screen:
		return

	var screen := _current_in_game_screen
	_current_in_game_screen = null
	EventBus.in_game_screen_closed.emit(screen)
	screen.queue_free()
	if _current_screen_needs_mouse:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _on_player_spawned(player: Player) -> void:
	player_hud.connect_to_player(player)
	in_game_screen.connect_to_player(player)
