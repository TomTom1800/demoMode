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
	print_tree_pretty()
	load_level()

# Loads the level from levels folder and sets them up
func load_level():
	print("Level loading...")
	gameOn = false

	# If level exists, clear it and add the wanted level
	if level:
		$LevelHolder.remove_child(level)
		level.queue_free()

	level = levels[index].instantiate()
	$LevelHolder.add_child(level)
	
	# Reset score, points, collectables etc.
	score = 0
	totals = {}
	collected = {}
	
	var pellets: TileMapLayer = level.get_node("Pellets")
	for cell in pellets.get_used_cells():
		var source = pellets.tile_set.get_source(pellets.get_cell_source_id(cell))
		
		# Check that the item is a .tscn (scene tile)
		if source is TileSetScenesCollectionSource:
			var scene = source.get_scene_tile_scene(pellets.get_cell_alternative_tile(cell))
			var kind = scene.resource_path.get_file().get_basename() #for example res://levels/coin.tscn → "coin"
			totals[kind] = totals.get(kind, 0) + 1
	for type in ITEM_TYPES:
		total += totals.get(type, 0)
	
	# Debug
	print(totals)
	
	# Teleport the player to Spawn node (Spawn node (marker2D) must be on every level)
	$Player.teleport(level.get_node("Spawn").global_position)
	print("Level loading done")
	
	# Update bars
	update_progress_bars("")

# Counts a picked-up item and changes level once all points are collected
func items_collected(item: String):
	collected[item] = collected.get(item, 0) + 1
	
	# Count score if item is a "point" item
	if item in ITEM_TYPES:
		score += 1
		update_progress_bars(item)

	print(item, ": ", collected[item], "/", totals.get(item, 0))

	# If everything has been collected and next level exists -> go next level
	if score == total:
		if index + 1 < levels.size():
			index += 1
			load_level.call_deferred()
	# Open gate if key was collected
	open_gate.call_deferred(item)
			
# Opens every door whose lock matches the key, e.g. "gold_key" opens "gold"
func open_gate(item: String):
	if not item.ends_with("_key"):
		return

	var color = item.trim_suffix("_key")
	
	# If level doesn't have Doors node then return
	var doors: TileMapLayer = level.get_node_or_null("Doors")
	if not doors:
		return
	
	for cell in doors.get_used_cells():
		if doors.get_cell_tile_data(cell).get_custom_data("lock") == color:
			doors.erase_cell(cell)
			get_tree().call_group("enemies", "unblock", cell)

# Fills the bar according to the coins collected
# ITEM_TYPES only for "points"
const ITEM_TYPES: Array[String] = ["coin", "blue_flask", "red_flask", "heart"]

# To remmeber other items that exist
const OTHER_ITEMS: Array[String] = ["gold_key", "silver_key"]

# Updates one progress bar, or all of them if item is ""
func update_progress_bars(item: String = ""):
	print("updating progress bar with item: ", item)
	if item == "":
		for type in ITEM_TYPES:
			update_progress_bars(type)
		return

	var bar: ProgressBar = get_node_or_null("HUD/" + item + "Bar")
	print(bar)
	if bar == null:
		print("error")
		return  # no bar for this item
	print("updating")
	bar.max_value = max(totals.get(item, 0), 1)
	bar.value = collected.get(item, 0)
	
