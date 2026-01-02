extends Node3D

@export var camera_ball: Camera3D
@export var camera_pins: Camera3D
@export var camera_top: Camera3D

var cameras := []
var current_camera := 0 # 0=ball,1=pins,2=top

func _ready():
	cameras = [camera_ball, camera_pins, camera_top]
	show_camera(0)

func _process(delta):
	if Input.is_action_just_pressed("switch_camera"):
		next_camera()

func show_camera(index: int):
	current_camera = index % cameras.size()
	for i in range(cameras.size()):
		cameras[i].current = i == current_camera

func next_camera():
	show_camera(current_camera + 1)

func show_ball_camera(): show_camera(0)
func show_pins_camera(): show_camera(1)
func show_top_camera(): show_camera(2)
