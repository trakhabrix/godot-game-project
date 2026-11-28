extends Control

@onready var grid: GridContainer = find_child("GridContainer", true, false) as GridContainer

func _ready() -> void:
	await load_leaderboard()

func load_leaderboard() -> void:
	if grid == null:
		push_warning("GridContainer not found in leaderboard scene.")
		return

	# Remove old nodes before adding new cells
	for child in grid.get_children():
		child.queue_free()

	# Fetch a larger batch so deduplicating still leaves enough unique players
	var sw_result: Dictionary = await SilentWolf.Scores.get_scores(50).sw_get_scores_complete
	var raw_scores: Array = sw_result.get("scores", [])

	if raw_scores.is_empty() and SilentWolf.Scores.scores is Array:
		raw_scores = SilentWolf.Scores.scores

	var unique_best_scores: Array = get_best_scores_by_player(raw_scores)

	var limit: int = mini(unique_best_scores.size(), 10)
	for i in range(limit):
		var entry: Dictionary = unique_best_scores[i]
		var rank_text := str(i + 1)
		var player_name := str(entry.get("player_name", "Player"))
		var score_text := str(int(entry.get("score", 0)))

		add_row(rank_text, player_name, score_text)

func get_best_scores_by_player(scores_list: Array) -> Array:
	var best_by_name: Dictionary = {}

	for entry in scores_list:
		if not (entry is Dictionary):
			continue

		var raw_name := str(entry.get("player_name", "Player")).strip_edges()
		if raw_name.is_empty():
			raw_name = "Player"

		var key := raw_name.to_lower()
		var score_val := int(entry.get("score", 0))

		if not best_by_name.has(key) or score_val > int(best_by_name[key].get("score", 0)):
			best_by_name[key] = entry

	var result: Array = best_by_name.values()
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("score", 0)) > int(b.get("score", 0))
	)
	return result

func add_row(rank_text: String, player_name: String, score_text: String) -> void:
	var rank_label := Label.new()
	rank_label.text = rank_text
	rank_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	grid.add_child(rank_label)

	var name_label := Label.new()
	name_label.text = player_name
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	grid.add_child(name_label)

	var score_label := Label.new()
	score_label.text = score_text
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	grid.add_child(score_label)

func _on_button_pressed() -> void:
	if get_parent() != get_tree().root:
		queue_free()
	else:
		get_tree().change_scene_to_file("res://scenes/main.tscn")
