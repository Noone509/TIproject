extends CharacterBody2D


@export var speed: float = 130.0
@export var max_hp: int = 2
@export var preferred_distance: float = 180.0
@export var orbit_strength: float = 1.1          # how strongly it wants to circle
@export var separation_radius: float = 32.0
@export var separation_strength: float = 90.0


@export var shoot_min_interval: float = 1.5
@export var shoot_max_interval: float = 3.0
@export var bullet_scene: PackedScene           


var hp: int
var player: Node2D = null
var shoot_timer: float = 0.0
var orbit_direction: float = 1.0                 # 1 = clockwise, -1 = counter-clockwise


func _ready() -> void:
		hp = max_hp
		add_to_group("enemies")
		player = get_tree().get_first_node_in_group("player")
		motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
		
		# Randomize starting orbit direction and first shot time
		orbit_direction = 1.0 if randf() > 0.5 else -1.0
		shoot_timer = randf_range(0.3, 1.2)


func _physics_process(delta: float) -> void:
		if player == null or not is_instance_valid(player):
				velocity = Vector2.ZERO
				return
		
		var to_player = player.global_position - global_position
		var dist = to_player.length()
		var dir_to_player = to_player.normalized()
		
		# --- Desired movement: keep distance + orbit ---
		var desired = Vector2.ZERO
		
		# 1. Distance control (push in or out)
		var distance_error = dist - preferred_distance
		desired -= dir_to_player * distance_error * 0.8   # spring-like
		
		# 2. Orbit (perpendicular to player)
		var orbit_dir = Vector2(-dir_to_player.y, dir_to_player.x) * orbit_direction
		desired += orbit_dir * orbit_strength * preferred_distance * 0.6
		
		# 3. Separation from other enemies
		var separation = Vector2.ZERO
		for other in get_tree().get_nodes_in_group("enemies"):
				if other == self or not is_instance_valid(other):
						continue
				var offset = global_position - other.global_position
				var d = offset.length()
				if d < separation_radius and d > 0.0:
						separation += offset.normalized() / d
		
		if separation != Vector2.ZERO:
				desired += separation.normalized() * separation_strength
		
		# Apply movement
		if desired.length() > 0.1:
				velocity = desired.normalized() * speed
		else:
				velocity = Vector2.ZERO
		
		move_and_slide()
		
		# --- Shooting ---
		shoot_timer -= delta
		if shoot_timer <= 0.0:
				shoot()
				shoot_timer = randf_range(shoot_min_interval, shoot_max_interval)


func shoot() -> void:
		if bullet_scene == null or player == null:
				return
		
		var bullet = bullet_scene.instantiate()
		get_tree().current_scene.add_child(bullet)
		bullet.global_position = global_position
		
		# Aim at the player's position at the moment of firing
		var direction = (player.global_position - global_position).normalized()
		if bullet.has_method("setup"):
				bullet.setup(direction)
		else:
				# fallback if you use a different bullet API
				bullet.direction = direction


func take_damage(amount: int) -> void:
		hp -= amount
		print("Ranged enemy hit! HP left: ", hp)
		
		modulate = Color.BLUE
		await get_tree().create_timer(0.1).timeout
		modulate = Color.ORANGE   # different color so you can tell them apart
		
		if hp <= 0:
				die()


func die() -> void:
		print("Ranged enemy died!")
		queue_free()
