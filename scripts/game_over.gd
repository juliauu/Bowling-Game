extends CanvasLayer

@onready var label_score := $LabelFinalScore
@onready var btn_restart := $ButtonRestart
@onready var sfx_game_over := $AudioStreamPlayer3D
@onready var game_manager = GameManager

func _ready():
	GameManager.game_over = self
	self.visible = false
	btn_restart.pressed.connect(_on_restart_pressed)

func show_game_over(final_score):
	self.visible = true
	sfx_game_over.play()
	label_score.text = "Your Score: " + str(final_score)

func _on_restart_pressed():
	self.visible = false
	game_manager.restart_game()
