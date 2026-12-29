extends Node

@export var levels: Array[PackedScene]


var index := 0
var level: Node
var score := 0
var total := 0
var gameOn := false
var totals := {}
var collected := {}

func _ready():
	print(name, " ", get_path(), " ", levels)
	load_level()

func load_level():
	gameOn = false

	if level:
		$LevelHolder.remove_child(level)
		level.queue_free()

	level = levels[index].instantiate()
	$LevelHolder.add_child(level)
	score = 0

	totals = {}
	collected = {}
	var pellets: TileMapLayer = level.get_node("Pellets")
	for cell in pellets.get_used_cells():
		var source = pellets.tile_set.get_source(pellets.get_cell_source_id(cell))
		if source is TileSetScenesCollectionSource:
			var scene = source.get_scene_tile_scene(pellets.get_cell_alternative_tile(cell))
			var kind = scene.resource_path.get_file().get_basename()
			totals[kind] = totals.get(kind, 0) + 1
	total = totals.get("coin", 0)  # coins needed to finish the level
	print(totals)
	
	$Player.teleport(level.get_node("Spawn").global_position)
#	print("Spawn: ", level.get_node("Spawn").global_position, " Player: ", $Player.global_position)
	print("Level loading done")

func coin_collected():
	score += 1
	if score == total and index + 1 < levels.size():
		index += 1
		load_level.call_deferred()
