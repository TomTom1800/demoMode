extends Node

var total_pellets := 0
var playerScore := 0
var levelOver := false

@export_file("*.tscn") var next_level: String

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	total_pellets = $"Pellets".get_used_cells().size()
	print("Pellets in level: ", total_pellets)
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	playerScore = $"Player".score
	if (playerScore == total_pellets and levelOver == false):
		level_complete()
	pass

func level_complete():
	levelOver = true
	if next_level.is_empty():
		print("No more levels")
		return

	print("NEXT LEVEL")
	get_tree().change_scene_to_file.call_deferred(next_level)
	
	pass
	
