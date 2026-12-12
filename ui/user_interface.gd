extends CanvasLayer

@export var quest_updated_sound: AudioStream

@onready var player_hud: PlayerHud = $PlayerHud
@onready var in_game_screen: InGameScreen = $InGameScreen
@onready var in_game_menu: InGameMenu = $InGameMenu
@onready var main_menu: MainMenu = $MainMenu
@onready var game_over_screen: GameOverScreen = $GameOverScreen
@onready var loading_screen: LoadingScreen = $LoadingScreen
@onready var screen_fade: ColorRect = $ScreenFade

var _current_in_game_screen: Control
var _current_screen_needs_mouse: bool


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	EventBus.player_spawned.connect(_on_player_spawned)
	EventBus.quest_started.connect(_on_quest_started)
	EventBus.quest_updated.connect(_on_quest_updated)
	EventBus.quest_completed.connect(_on_quest_completed)
	EventBus.quest_failed.connect(_on_quest_failed)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)


func _input(event: InputEvent) -> void:
	if _current_in_game_screen && event.is_action_pressed("menu"):
		close_in_game_screen()
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if _current_in_game_screen:
		return
	if main_menu.visible:
		return

	if not in_game_menu.visible and event.is_action_pressed("inventory"):
		if in_game_screen.visible:
			in_game_screen.hide_screen()
		else:
			in_game_screen.show_screen()

	if event.is_action_pressed("menu"):
		if in_game_screen.visible:
			in_game_screen.hide_screen()
		elif in_game_menu.visible:
			in_game_menu.hide_screen()
		elif game_over_screen.visible:
			game_over_screen.esc_pressed()
		else:
			in_game_menu.show_screen()


func show_main_menu() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	GameManager.game_state = GameManager.GameState.TITLE
	main_menu.show()
	player_hud.hide()


func hide_main_menu() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	main_menu.hide()
	player_hud.show()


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


func show_game_over() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	GameManager.game_state = GameManager.GameState.DEAD
	game_over_screen.show()


func show_dialogue(dialogue: DialogueResource, cue: String, extra_game_states: Array) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	DialogueManager.show_dialogue_balloon(dialogue, cue, extra_game_states)
	EventBus.dialogue_started.emit()


func show_loading_screen(level_path: String) -> void:
	await _fade_out()
	loading_screen.init_for_level(level_path)
	loading_screen.show()
	await _fade_in()


func hide_loading_screen() -> void:
	await _fade_out()
	loading_screen.hide()
	await _fade_in()


func _on_player_spawned(player: Player) -> void:
	player_hud.connect_to_player(player)
	in_game_screen.connect_to_player(player)


func _on_quest_started(quest: QuestData) -> void:
	EventBus.show_notification.emit(tr("QUEST ACTION Started") + ": " + tr(quest.title))
	AudioManager.play_ui_sound(quest_updated_sound)


func _on_quest_updated(quest: QuestData) -> void:
	EventBus.show_notification.emit(tr("QUEST ACTION Updated") + ": " + tr(quest.title))
	AudioManager.play_ui_sound(quest_updated_sound)


func _on_quest_completed(quest: QuestData) -> void:
	EventBus.show_notification.emit(tr("QUEST ACTION Completed") + ": " + tr(quest.title))
	AudioManager.play_ui_sound(quest_updated_sound)


func _on_quest_failed(quest: QuestData) -> void:
	EventBus.show_notification.emit(tr("QUEST ACTION Failed") + ": " + tr(quest.title))
	AudioManager.play_ui_sound(quest_updated_sound)


func _on_dialogue_ended(_dialogue: DialogueResource) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	EventBus.dialogue_stopped.emit()


func _fade_out() -> void:
	screen_fade.visible = true
	screen_fade.modulate = Color.TRANSPARENT
	var tween := create_tween()
	tween.tween_property(screen_fade, "modulate", Color.WHITE, 0.3)
	await tween.finished


func _fade_in() -> void:
	screen_fade.modulate = Color.WHITE
	var tween := create_tween()
	tween.tween_property(screen_fade, "modulate", Color.TRANSPARENT, 0.3)
	await tween.finished
	screen_fade.visible = false
