extends Button
@onready var game_manager = GameManager

func _ready() -> void:
	pressed.connect(_on_pressed)

func _on_pressed() -> void:
	game_manager.restart_game()
