extends Node3D

@onready var audio_streamer = $Ambient

func _ready():
	audio_streamer.play()
