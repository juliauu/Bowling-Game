extends RigidBody3D
@export var fall_confirm_time := 1.0 
var fall_timer := 0.0
var is_falling := false

@export var fall_angle: float = 30.0
var counted = false
var start_position: Vector3
var start_rotation: Quaternion

func _ready(): 
	start_position = global_position 
	start_rotation = global_transform.basis.get_rotation_quaternion()

func _physics_process(delta):
	if counted: return

	var tilt = rotation_degrees
	var fallen = abs(tilt.x) > fall_angle or abs(tilt.z) > fall_angle

	if fallen or global_position.y < -5:
		fall_timer += delta
		if fall_timer >= fall_confirm_time:
			counted = true
			add_score()
	else:
		fall_timer = 0.0

func add_score():
	GameManager.register_pin_fall()
