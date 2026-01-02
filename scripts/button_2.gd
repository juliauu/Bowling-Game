extends Button
@onready var camera_manager = get_node("/root/Node3D/CameraManager")

func _ready() -> void:
	pressed.connect(_on_pressed)

func _on_pressed() -> void:
	if is_instance_valid(camera_manager):
		camera_manager.next_camera()
		
