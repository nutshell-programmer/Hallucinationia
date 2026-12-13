extends CanvasLayer

@onready var monster_texture = $TextureRect

func _ready():
	monster_texture.visible = false


func jumpscare():
	monster_texture.visible = true
