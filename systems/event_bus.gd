extends Node

@warning_ignore_start("unused_signal")

signal player_spawned(player: Player)

signal new_game_started
signal load_level_started
signal load_level_progress(value: float)
signal load_level_finished

signal interactable_changed

signal show_notification(text: String)

signal in_game_screen_shown(screen: Control)
signal in_game_screen_closed(screen: Control)

signal quest_started(quest: QuestData)
signal quest_updated(quest: QuestData)
signal quest_completed(quest: QuestData)
signal quest_failed(quest: QuestData)

signal settings_changed

signal dialogue_started
signal dialogue_stopped

signal free_camera_mode_changed
