extends Area2D

@export var health: int = 5

func _ready() -> void:
	body_entered.connect(_on_body_entered) 

func _on_body_entered(body: Node2D) -> void:
	print("Player touched")
	if body.is_in_group("player"):
		body.health += health
		body.health_bar.value += health
		queue_free()
