extends Area2D
# Coin is one of the 5 different collectables the player needs to collect in order to clear a level.

# connects signal to _on_body_entered function
func _ready():
	body_entered.connect(_on_body_entered)

# if body with "collect_item" method in its script enters, the object gets collected and is removed.
func _on_body_entered(body):
	if body.has_method("collect_item"):
		body.collect_item("silver_key")
		get_parent().queue_free()
