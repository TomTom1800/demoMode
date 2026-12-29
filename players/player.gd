extends CharacterBody2D

@export var speed: float = 64.0
@export var tile_size: int = 16

var direction := Vector2.ZERO
var next_direction := Vector2.ZERO
var target := Vector2.ZERO
var score := 0


func _ready():
	add_to_group("player")
	global_position = get_nearest_grid_center()
	target = global_position

func _physics_process(delta):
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

		if moving:
			if can_move(next_direction):
				direction = next_direction
			if can_move(direction):
				target += direction * tile_size
				get_tree().current_scene.gameOn = true

	global_position = global_position.move_toward(target, step)


func get_nearest_grid_center() -> Vector2:
	var offset = Vector2(tile_size / 2.0, tile_size / 2.0)
	return (global_position - offset).snapped(Vector2(tile_size, tile_size)) + offset

func can_move(dir: Vector2) -> bool:
	if dir == Vector2.ZERO:
		return false

	var query = PhysicsRayQueryParameters2D.create(
		global_position,
		global_position + dir * tile_size
	)
	query.exclude = [get_rid()]

	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()

func collect_item(item: String):
	score += 1
	var total = get_parent().total
	print("Score: ", score, "/", total)
	if score == total:
		print("Level complete!")
		get_parent().index += 1
		get_parent().load_level()

func add_point():
	get_tree().current_scene.coin_collected()

func teleport(pos: Vector2):
	global_position = pos
	global_position = get_nearest_grid_center()
	target = global_position
	direction = Vector2.ZERO
	next_direction = Vector2.ZERO
	print("Player teleported")
