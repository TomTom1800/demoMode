extends Area2D

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.has_method("collect_coin"):
		body.collect_coin()
		get_parent().queue_free()  # removes the whole coin
