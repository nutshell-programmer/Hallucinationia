extends CanvasLayer

@onready var monster_texture = $TextureRect

func _ready():
	monster_texture.visible = false


func jumpscare():
	monster_texture.visible = true
	
	await get_tree().create_timer(1.5).timeout
	
	monster_texture.visible = false
