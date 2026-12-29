extends Node

@export var levels: Array[PackedScene]


var index := 0
var level: Node
var score := 0
var total := 0
var gameOn := false

func _ready():
	print(name, " ", get_path(), " ", levels)
	load_level()

func load_level():
	gameOn = false
	print("done 1")
	if level:
		$LevelHolder.remove_child(level)
		level.queue_free()
		print("done 2")
	level = levels[index].instantiate()
	$LevelHolder.add_child(level)
	score = 0
	print("done 3")
	total = level.get_node("Pellets").get_used_cells().size()
	$Player.teleport(level.get_node("Spawn").global_position)
	print("Spawn: ", level.get_node("Spawn").global_position, " Player: ", $Player.global_position)
	print("done 4")

func coin_collected():
	score += 1
	if score == total and index + 1 < levels.size():
		index += 1
		load_level.call_deferred()
