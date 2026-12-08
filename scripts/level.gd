extends Node2D

var score = 0

@onready var score_label: Label = $Control/Score
@onready var name_input: LineEdit = find_child("LineEdit", true, false) as LineEdit
@onready var submit_button: Button = $Control/Submit

var score_submitted := false

func _ready() -> void:
	score = int(Global.score)
	if score_label:
		score_label.text = "Score: " + str(score)
	if name_input and not Global.player_name.is_empty():
		name_input.text = Global.player_name

func _on_submit_pressed() -> void:
	if score_submitted:
		return
	var entered_name := name_input.text.strip_edges() if name_input else ""
	Global.player_name = entered_name if not entered_name.is_empty() else "Player"
	
	if submit_button:
		submit_button.disabled = true
		submit_button.text = "Saving..."
		
	if Global.score > 0:
		var sw_result: Dictionary = await SilentWolf.Scores.save_score(Global.player_name, Global.score).sw_save_score_complete
		print("Saved Score result: ", sw_result)
		score_submitted = true
		if submit_button:
			submit_button.text = "Saved!"
	
func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_leaderboard_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/leaderboard.tscn")
