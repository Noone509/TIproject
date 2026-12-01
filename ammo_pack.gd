extends Area2D

@export var ammo: int = 5

func _ready() -> void:
	body_entered.connect(_on_body_entered) 

func _on_body_entered(body: Node2D) -> void:
	print("Player touched")
	if body.is_in_group("player"):
		body.ammo += ammo
		body.update_ammo_ui() # new
		queue_free()
