class_name LoadingScreen
extends Control

@onready var loading_progress: ProgressBar = %LoadingProgress


func _ready() -> void:
	EventBus.load_level_progress.connect(_on_loading_progress)


func init_for_level(_level_path: String) -> void:
	loading_progress.value = 0


func _on_loading_progress(progress_value: float) -> void:
	loading_progress.value = progress_value
