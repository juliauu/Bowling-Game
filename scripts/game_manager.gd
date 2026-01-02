extends Node

signal game_reset

const MAX_ROUNDS := 10
const THROWS_PER_ROUND := 2
const PINS_PER_FRAME := 10

var current_round := 1
var current_throw := 1

var score := 0
var frame_rolls: Array = []  
var pins_this_throw := 0
var pins_left := PINS_PER_FRAME

var extra_rolls_10th := [] 
var game_is_over := false

var game_ui: CanvasLayer 
var game_over: CanvasLayer 


func _ready():
	game_is_over = false

	if is_instance_valid(game_ui):
		game_ui.visible = true

	if is_instance_valid(game_over):
		game_over.visible = false

func setup_references():
	game_ui = get_node_or_null("/root/Node3D/GameWorld")
	game_over = get_node_or_null("/root/Node3D/GameOver")

func register_pin_fall():
	pins_this_throw += 1
	pins_left -= 1

func finish_throw():
	if game_is_over:
		return
		
	frame_rolls.append(pins_this_throw)

	if current_round == MAX_ROUNDS:
		if current_throw == 1:
			if pins_this_throw == 10:
				extra_rolls_10th = [0, 0]
				current_throw += 1
				pins_left = PINS_PER_FRAME
			else:
				current_throw += 1
		elif current_throw == 2:
			var first_roll = frame_rolls[frame_rolls.size() - 2]
			if first_roll == 10 or (first_roll + pins_this_throw == 10):
				if extra_rolls_10th.size() == 0:
					extra_rolls_10th = [0]
				current_throw += 1
				pins_left = PINS_PER_FRAME
			else:
				current_round += 1 
		elif current_throw == 3:
			current_round += 1
	else:
		if current_throw == 1 and pins_this_throw == 10:
			current_round += 1
			current_throw = 1
			pins_left = PINS_PER_FRAME
		else:
			current_throw += 1
			if current_throw > THROWS_PER_ROUND:
				current_round += 1
				current_throw = 1
				pins_left = PINS_PER_FRAME

	pins_this_throw = 0
	calculate_score()
	check_game_over()


func calculate_score():
	score = 0
	var roll_index := 0

	for frame in range(MAX_ROUNDS):
		if roll_index >= frame_rolls.size():
			break

		var first :int= frame_rolls[roll_index]
		var second := 0
		if roll_index + 1 < frame_rolls.size():
			second = frame_rolls[roll_index + 1]

		# Strike
		if first == 10:
			score += 10
			if roll_index + 1 < frame_rolls.size():
				score += frame_rolls[roll_index + 1]
			if roll_index + 2 < frame_rolls.size():
				score += frame_rolls[roll_index + 2]
			roll_index += 1
		# Spare
		elif first + second == 10:
			score += 10
			if roll_index + 2 < frame_rolls.size():
				score += frame_rolls[roll_index + 2]
			roll_index += 2
		# Normal
		else:
			score += first + second
			roll_index += 2

	for r in extra_rolls_10th:
		score += r

func get_frame_rolls(frame_number: int) -> Array:
	var rolls := []
	var index := 0

	for frame in range(frame_number - 1):
		if index >= frame_rolls.size():
			return []

		if frame_rolls[index] == 10:
			index += 1
		else:
			index += 2

	if index < frame_rolls.size():
		rolls.append(frame_rolls[index])
	if index + 1 < frame_rolls.size() and frame_rolls[index] != 10:
		rolls.append(frame_rolls[index + 1])
	return rolls

func add_extra_roll(value: int):
	if extra_rolls_10th.size() > 0:
		extra_rolls_10th.remove_at(0)
		frame_rolls.append(value)
	calculate_score()
	check_game_over() 
	
func restart_game():
	current_round = 1
	current_throw = 1
	score = 0
	frame_rolls = []
	pins_this_throw = 0
	pins_left = PINS_PER_FRAME
	extra_rolls_10th.clear()
	game_is_over=false
	if is_instance_valid(game_ui):
		game_ui.visible = true
	if is_instance_valid(game_over):
		game_over.visible = false	
	get_tree().reload_current_scene() 

func check_game_over():
	if current_round > MAX_ROUNDS:
		game_is_over = true
		if is_instance_valid(game_ui):
			game_ui.visible = false
		if is_instance_valid(game_over):
			game_over.show_game_over(score)
