extends CanvasLayer

@onready var grid := $VBoxContainer/GridContainer
@onready var label_round := $VBoxContainer/LabelRound
@onready var label_total := $VBoxContainer/LabelTotal
@onready var total := $Total
@onready var round := $Round

func _ready():
	GameManager.game_ui = self 
	self.visible = true
	_build_table()

func _process(delta):
	_update_table()
	round.text = "Frame: " + str(GameManager.current_round)
	total.text = "Total Score: " + str(GameManager.score)

func _build_table():
	for child in grid.get_children():
		child.queue_free()

	grid.columns = 4 
	
	grid.add_child(_make_label("Frame"))
	grid.add_child(_make_label("T1"))
	grid.add_child(_make_label("T2"))
	grid.add_child(_make_label("T3"))

	for i in range(1, GameManager.MAX_ROUNDS + 1):
		grid.add_child(_make_label(str(i))) 
		grid.add_child(_make_label("-"))   
		grid.add_child(_make_label("-"))   
		
		var l3 = _make_label("-")
		if i < 10:
			l3.modulate.a = 0 
		grid.add_child(l3)

func _update_table():
	var child_index := 4

	for frame in range(1, GameManager.MAX_ROUNDS + 1):
		var rolls = []
		if frame == 10:
			rolls = _get_10th_frame_rolls()
		else:
			rolls = GameManager.get_frame_rolls(frame)

		var r1 := "-"
		var r2 := "-"
		var r3 := "-"

		if rolls.size() > 0:
			r1 = "X" if rolls[0] == 10 else str(rolls[0])
		
		if rolls.size() > 1:
			if frame < 10:
				r2 = "/" if (rolls[0] + rolls[1] == 10) else str(rolls[1])
			else:
				if rolls[0] < 10 and rolls[0] + rolls[1] == 10: r2 = "/"
				else: r2 = "X" if rolls[1] == 10 else str(rolls[1])

		if frame == 10 and rolls.size() > 2:
			r3 = "X" if rolls[2] == 10 else str(rolls[2])

		grid.get_child(child_index + 1).text = r1
		grid.get_child(child_index + 2).text = r2
		grid.get_child(child_index + 3).text = r3

		child_index += 4

func _get_10th_frame_rolls() -> Array:
	var all_rolls = GameManager.frame_rolls
	var tenth_rolls = []
	
	var idx = 0
	for f in range(9):
		if idx < all_rolls.size():
			if all_rolls[idx] == 10: idx += 1
			else: idx += 2
	
	while idx < all_rolls.size():
		tenth_rolls.append(all_rolls[idx])
		idx += 1
	return tenth_rolls


func _make_label(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l
	
func show_game_over():
	self.visible = false
