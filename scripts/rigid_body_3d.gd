extends RigidBody3D
@onready var camera_manager = get_node("/root/Node3D/CameraManager")
@onready var pins_root = get_node("/root/Node3D/Tor2/PinContainer")
@onready var game_manager = GameManager

@onready var sfx_hit := $HitSound
var hit_played := false


@export var move_speed: float = 2.0
@export var move_range: float = 1.0

@export var min_launch_speed: float = 15.0
@export var max_launch_speed: float = 30.0
@export var charge_time: float = 1.5

@onready var power_bar: ProgressBar = get_node("/root/Node3D/GameWorld/Control/ProgressBar")


var has_launched: bool = false
var direction: float = 1.0
var start_x: float = 0.0

var is_charging: bool = false
var current_power: float = 0.0

var start_position: Vector3
var start_rotation: Quaternion


func _ready() -> void:
	GameManager.game_reset.connect(_on_game_reset)
	start_x = global_position.x
	start_position = global_position
	start_rotation = global_transform.basis.get_rotation_quaternion()

	if power_bar:
		power_bar.min_value = 0.0
		power_bar.max_value = 1.0
		power_bar.value = 0.0
		power_bar.visible = true
		
func _on_body_entered(body):
	if body.is_in_group("pins") and not hit_played:
		hit_played = true
		sfx_hit.play()


func _physics_process(delta: float) -> void:
	if GameManager.game_is_over:
		return

	if $AudioStreamPlayer3D:
		if linear_velocity.length() > 0.5 and not GameManager.game_is_over:
			if not $AudioStreamPlayer3D.playing:
				$AudioStreamPlayer3D.play()
			$AudioStreamPlayer3D.pitch_scale = clamp(
				1.0 + linear_velocity.length() * 0.05,
				1.0,
				1.3
			)
		else:
			if $AudioStreamPlayer3D.playing:
				$AudioStreamPlayer3D.stop()

	if has_launched:
		return

	# --- START CHARGING ---
	if Input.is_action_just_pressed("ui_accept") and not is_charging:
		is_charging = true
		current_power = 0.0

		if power_bar:
			power_bar.value = 0.0
			power_bar.visible = true

	# --- CHARGING ACTIVE ---
	if is_charging:
		current_power += delta / charge_time
		current_power = clamp(current_power, 0.0, 1.0)
		

		if power_bar:
			power_bar.value = current_power

		if Input.is_action_just_released("ui_accept"):
			var speed: float = lerp(min_launch_speed, max_launch_speed, current_power)
			throw_ball_with_power(speed)
		return

	# --- AUTO LEFT / RIGHT ---
	global_position.x += direction * move_speed * delta

	if global_position.x > start_x + move_range:
		direction = -1
	elif global_position.x < start_x - move_range:
		direction = 1


func throw_ball_with_power(power: float) -> void:
	has_launched = true
	hit_played = false
	is_charging = false
	camera_manager.show_pins_camera()

	linear_velocity = Vector3.ZERO
	linear_velocity.z = -power

	await get_tree().create_timer(8.0).timeout
	
	if not has_launched: 
		return
		
	if not is_inside_tree(): 
		return

	GameManager.finish_throw()
	

	if GameManager.pins_left == 10:
		reset_pins()

	reset_ball()


func reset_ball():
	if $AudioStreamPlayer3D.playing:
		$AudioStreamPlayer3D.stop()
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO

	global_position = start_position
	global_transform.basis = Basis(start_rotation)

	has_launched = false
	direction = 1.0
	camera_manager.show_ball_camera()
	power_bar.value = 0.0
	
	
func reset_pins():
	for pin in pins_root.get_children():
		pin.global_position = pin.start_position 
		pin.global_transform.basis = Basis(pin.start_rotation) 
		pin.linear_velocity = Vector3.ZERO 
		pin.angular_velocity = Vector3.ZERO
		pin.counted = false
		pin.visible = true  
		
func _on_game_reset():
	if $AudioStreamPlayer3D.playing:
		$AudioStreamPlayer3D.stop()
	reset_ball()
	reset_pins()
	has_launched = false
	is_charging = false
