extends CharacterBody2D

@export var speed: float = 64.0
@export var tile_size: int = 16

var direction := Vector2.ZERO
var next_direction := Vector2.ZERO
var target := Vector2.ZERO
var score := 0
var collected := {}



func _ready():
	print("Player loading...")
	add_to_group("player")
	global_position = get_nearest_grid_center()
	target = global_position
	print("Player loading done")

func _physics_process(delta):
	
	# Movement
	if Input.is_action_just_pressed("move_up"):
		next_direction = Vector2.UP
	elif Input.is_action_just_pressed("move_down"):
		next_direction = Vector2.DOWN
	elif Input.is_action_just_pressed("move_left"):
		next_direction = Vector2.LEFT
	elif Input.is_action_just_pressed("move_right"):
		next_direction = Vector2.RIGHT

	var moving = (
		Input.is_action_pressed("move_up") or
		Input.is_action_pressed("move_down") or
		Input.is_action_pressed("move_left") or
		Input.is_action_pressed("move_right")
	)

	var step = speed * delta

	# Only make decisions when we arrive at a tile center
	if global_position.distance_to(target) <= step:
		global_position = target

		# Allows prefiring the movements beforehand
		if moving:
			if can_move(next_direction):
				direction = next_direction
			if can_move(direction):
				target += direction * tile_size
				get_tree().current_scene.gameOn = true

	global_position = global_position.move_toward(target, step)

# Calculate the closest grid center
func get_nearest_grid_center() -> Vector2:
	var offset = Vector2(tile_size / 2.0, tile_size / 2.0)
	return (global_position - offset).snapped(Vector2(tile_size, tile_size)) + offset

# If can't move then speed is 0
func can_move(dir: Vector2) -> bool:
	if dir == Vector2.ZERO:
		return false
	if not gate_allows(dir):
		return false
	
	# Checks if the tile is free in the direction of dir
	var query = PhysicsRayQueryParameters2D.create(
		global_position,
		global_position + dir * tile_size
	)
	query.exclude = [get_rid()]

	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()

# Item collection
func collect_item(item: String):
	get_parent().items_collected(item)


# Teleporting, currently used for spawning the player in levels
func teleport(pos: Vector2):
	global_position = pos
	global_position = get_nearest_grid_center()
	target = global_position
	direction = Vector2.ZERO
	next_direction = Vector2.ZERO
	collected = {}
	print("Player teleported")


# One-way gates can only be entered and left in their own direction
func gate_allows(dir: Vector2) -> bool:
	var walls: TileMapLayer = get_parent().level.get_node("Walls")
	var cell = walls.local_to_map(walls.to_local(global_position))

	for c in [cell, cell + Vector2i(dir)]:
		var data = walls.get_cell_tile_data(c)
		if data:
			var one_way: Vector2i = data.get_custom_data("one_way")
			if one_way != Vector2i.ZERO and one_way != Vector2i(dir):
				return false
	return true
