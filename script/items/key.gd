extends StaticBody3D

const KEY_ICON := preload("res://assets/Icons/key.png")

func _ready() -> void:
	var glow := OmniLight3D.new()
	glow.name = "KeyGlow"
	glow.position = Vector3(0, 1.1, 0)
	glow.light_color = Color(1.0, 0.62, 0.22)
	glow.light_energy = 0.85
	glow.omni_range = 3.0
	glow.shadow_enabled = false
	add_child(glow)

func get_interaction_prompt() -> String:
	return "TOCÁ RECOGER PARA AGARRAR LA LLAVE"

func interact() -> void:
	Inventory.add_item("key", KEY_ICON)
	queue_free()
