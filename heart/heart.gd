extends Control

# player.gd sets heart.insanity (0 to 11) every frame.

var insanity = 0.0

@onready var anim = $AnimatedSprite2D
@onready var pointer = $Bar/Pointer


func _process(delta):
	# the animation plays at 12 fps = 1 beat per second (60 bpm) (calm speed).
	# at 11 insanity it plays 3x as fast (180 bpm).
	# change the 2 to make it go even faster at the end
	anim.speed_scale = 1 + (insanity / 11.0) * 2

	# move the arrow up the bar.
	# in bar.png, 0 is at y=116 and every number is 8 pixels higher (so 11 is at y=28)
	pointer.position.y = round(116 - insanity * 8)
