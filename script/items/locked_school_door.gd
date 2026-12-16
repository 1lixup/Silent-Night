extends StaticBody3D

var opened := false

func interact() -> void:
	if opened:
		return
	if Inventory.has_item("key"):
		opened = true
		Inventory.remove_item("key")
		collision_layer = 0
		collision_mask = 0
		var tween := create_tween()
		tween.tween_property(self, "rotation:y", deg_to_rad(88.0), 0.65)
	else:
		var player := get_tree().get_first_node_in_group("player")
		if player != null:
			var label := player.get_node_or_null("CanvasLayer/BoxContainer/KeyText")
			if label is Label:
				label.text = "ESTÁ CERRADA. NECESITÁS UNA LLAVE."
				label.show()
