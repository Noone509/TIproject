extends Area2D

@export var speed: float = 320.0
@export var damage: int = 2
@export var lifetime: float = 4.0

var direction: Vector2 = Vector2.RIGHT
var alive: bool = true

func _ready() -> void:
	# Ignore other enemies and other bullets
	set_collision_mask_value(1, true)   # world / walls (adjust layer if needed)
	set_collision_mask_value(2, true)   # player
	# Do NOT collide with enemies (layer 3 or whatever you use)
	
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	
	# Auto-despawn
	get_tree().create_timer(lifetime).timeout.connect(queue_free)

func setup(dir: Vector2) -> void:
	direction = dir.normalized()
	rotation = direction.angle()

func _physics_process(delta: float) -> void:
	if not alive:
		return
	global_position += direction * speed * delta

func _on_body_entered(body: Node2D) -> void:
	if not alive:
		return
	
	# Hit player
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(damage)
		_destroy()
		return
	
	# Hit walls / obstacles (anything that is NOT an enemy and NOT another bullet)
	if not body.is_in_group("enemies"):
		_destroy()

func _on_area_entered(area: Area2D) -> void:
	# Optional: destroy on hitting certain area obstacles
	if area.is_in_group("obstacles"):
		_destroy()

func _destroy() -> void:
	alive = false
	queue_free()
