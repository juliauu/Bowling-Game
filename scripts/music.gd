extends AudioStreamPlayer3D

@onready var music := get_node("/root/Node3D/Music")

func _ready():
	if not music.playing:
		music.play()
