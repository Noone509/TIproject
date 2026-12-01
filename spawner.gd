extends Node2D

@export_group("Enemy Types")
@export var enemy_scenes: Array[PackedScene] = [] # Drag  scenes
@export var spawn_weights: Array[float] = [1.0, 1.0] # Higher number = more common
@export_group("Spawn Limits")
@export var max_enemies: int = 40 # Hard cap on total enemies
@export var spawn_interval: float = 1.2 # Seconds between spawn attempts
@export_group("Spawn Area")
@export var min_spawn_distance: float = 450.0 # Closest enemies can appear
@export var max_spawn_distance: float = 900.0 # Farthest enemies can appear
@export var spawn_check_radius: float = 24.0 # How much clear space is needed
@export_group("Debug")
@export var debug_prints: bool = true
@export var draw_spawn_area: bool = false # Draws circles in editor/ game

var player: Node2D = null
var timer: Timer

func _ready() -> void:
	# Find the player
	player = get_tree().get_first_node_in_group("player")
# Create timer
	timer = Timer.new()
	timer.wait_time = spawn_interval
	timer.autostart = true
	timer.timeout.connect(_on_spawn_timer_timeout)
	add_child(timer)
	if debug_prints:
		print("Spawner ready. Max enemies: ", max_enemies)
func _on_spawn_timer_timeout() -> void:
	print("TIMER STARTED")
	if player == null or not is_instance_valid(player):
		print("Player not found")
		player = get_tree().get_first_node_in_group("player")
		return
# Check enemy cap
	var current_enemies = get_tree().get_nodes_in_group("enemies").size()
	if current_enemies >= max_enemies:
		if debug_prints:
			print("Enemy cap reached (", current_enemies, "/", max_enemies, ")")
		return
# Try to find a valid spawn position
	var spawn_pos = get_valid_spawn_position()
	print("valid spawn pos")
	if spawn_pos == Vector2.ZERO:
		if debug_prints:
			print("Could not find free spawn position")
		return
# Choose which enemy to spawn
	var enemy_scene = get_random_enemy_scene()
	print(enemy_scene)
	if enemy_scene == null:
		print("Enemy scene not found")
		return
# Spawn
	var enemy = enemy_scene.instantiate()
	get_tree().current_scene.add_child.call_deferred(enemy)
	enemy.global_position = spawn_pos
	if debug_prints:
		print("Spawned enemy at ", spawn_pos, " | Total enemies: ", current_enemies+ 1)
func get_random_enemy_scene() -> PackedScene:
	print("Gettig scenes...")
	if enemy_scenes.is_empty():
		push_warning("No enemy scenes assigned to spawner!")
	return null

	
# Weighted random selection
	var total_weight := 0.0
	for w in spawn_weights:
		total_weight += w
	var roll = randf() * total_weight
	var current := 0.0
	for i in enemy_scenes.size():
		var weight = spawn_weights[i] if i < spawn_weights.size() else 1.0
		current += weight
		if roll <= current:
			return enemy_scenes[i]
	return enemy_scenes[0]
	
func get_valid_spawn_position() -> Vector2:
	# Try several times to find a free spot
	for i in 12:
		var angle = randf() * TAU
		var distance = randf_range(min_spawn_distance, max_spawn_distance)
		var offset = Vector2(cos(angle), sin(angle)) * distance
		var test_pos = player.global_position + offset
		if is_position_free(test_pos):
			return test_pos
	return Vector2.ZERO # Failed to find a spot
	
func is_position_free(pos: Vector2) -> bool:
	var space = get_world_2d().direct_space_state
	var params = PhysicsShapeQueryParameters2D.new()
	var shape = CircleShape2D.new()
	shape.radius = spawn_check_radius
	params.shape = shape
	params.transform = Transform2D(0, pos)
	params.collision_mask = 1 # ← Change this to your wall/obstacle layer(s)
	var results = space.intersect_shape(params, 1)
	return results.is_empty()

func _draw() -> void:
	if not draw_spawn_area or player == null:
		return
	draw_arc(to_local(player.global_position), min_spawn_distance, 0, TAU, 64,
	Color.YELLOW, 2.0)
	draw_arc(to_local(player.global_position), max_spawn_distance, 0, TAU, 64,
	Color.RED, 2.0)
