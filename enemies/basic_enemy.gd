extends AnimatedSprite2D

@export var speed: float = 48.0  # slower than the player (64)

var astar := AStarGrid2D.new()
var target: Vector2
@onready var walls: TileMapLayer = owner.get_node("Walls")
@onready var player: Node2D = get_tree().current_scene.get_node("Player")

func _ready():
	print("Scene: ", get_tree().current_scene.name)
	print("Walls: ", get_tree().current_scene.get_node_or_null("Walls"))
	astar.region = walls.get_used_rect()
	astar.cell_size = walls.tile_set.tile_size
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	astar.update()

	# Mark tiles that have collision as solid
	for cell in walls.get_used_cells():
		if walls.get_cell_tile_data(cell).get_collision_polygons_count(0) > 0:
			astar.set_point_solid(cell)

	global_position = cell_center(cell_at(global_position))
	target = global_position
	$Area2D.body_entered.connect(_on_body_entered)

func _physics_process(delta):
	if not get_tree().current_scene.gameOn:
		return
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

func cell_at(pos: Vector2) -> Vector2i:
	return walls.local_to_map(walls.to_local(pos))

func cell_center(cell: Vector2i) -> Vector2:
	return walls.to_global(walls.map_to_local(cell))

func _on_body_entered(body):
	print("body entered: ", body.name)
	if body.is_in_group("player"):
		print("Player found")
		get_tree().reload_current_scene.call_deferred()
