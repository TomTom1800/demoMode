extends AnimatedSprite2D

@export var speed: float = 48.0  # slower than the player (64)
var astar := AStarGrid2D.new()
var target: Vector2
@onready var walls: TileMapLayer = owner.get_node("Walls")
@onready var player: Node2D = get_tree().current_scene.get_node("Player")

func _ready():
	print("Enemy loading...")
	astar.region = walls.get_used_rect()
	astar.cell_size = walls.tile_set.tile_size
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	astar.update()

	# Mark walls and player-only gates as solid for the enemy
	for cell in walls.get_used_cells():
		var data = walls.get_cell_tile_data(cell)
		if data.get_collision_polygons_count(0) > 0 \
			or data.get_custom_data("player_only") \
			or data.get_custom_data("one_way") != Vector2i.ZERO:
			astar.set_point_solid(cell)

	# Centers the enemy to its starting square
	global_position = cell_center(cell_at(global_position))
	target = global_position
	$Area2D.body_entered.connect(_on_body_entered)
	print("Enemy loading done")
	
	# Enemies treat doors as walls
	add_to_group("enemies")
	var doors: TileMapLayer = owner.get_node_or_null("Doors")
	if doors:
		for cell in doors.get_used_cells():
			if astar.is_in_boundsv(cell):
				astar.set_point_solid(cell)

func _physics_process(delta):
	# Opponent starts executing its operations only when the game is on
	if not get_tree().current_scene.gameOn:
		return
		
	# Only move while visible on the player's screen
	if not $VisibleOnScreenNotifier2D.is_on_screen():
		return
		
	# Handling enemy movement
	var step = speed * delta
	if global_position.distance_to(target) <= step:
		global_position = target
		var from = cell_at(global_position)
		var to = cell_at(player.global_position)

		if astar.is_in_boundsv(from) and astar.is_in_boundsv(to):
			var path = astar.get_id_path(from, to)
			if path.size() > 1:
				target = cell_center(path[1])  # path[0] is the current tile

	global_position = global_position.move_toward(target, step)

# Tells the cell coordinates from pixel coordinates. I.e. 166px, 12px is at cell (12, 1)
func cell_at(pos: Vector2) -> Vector2i:
	return walls.local_to_map(walls.to_local(pos))

# Where is the center of the current cell
func cell_center(cell: Vector2i) -> Vector2:
	return walls.to_global(walls.map_to_local(cell))

# Executes if the enemy collision hits another collision shape. Used to detect the player.
func _on_body_entered(body):
	print("body entered: ", body.name)
	if body.is_in_group("player"):
		print("Basic enemy killed the player")
		get_tree().current_scene.load_level.call_deferred()

# Called when a door opens so enemies can pass through
func unblock(cell: Vector2i):
	if astar.is_in_boundsv(cell):
		astar.set_point_solid(cell, false)
