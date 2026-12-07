extends CharacterBody3D

var speed = 5
var gravity = 20
var cam_sen = 0.3
@onready var camera = $Camera3D
@onready var sanity_bar = $"UI/Sanity Bar"
var sanity_increase = 0.2
var fill = sanity_bar.get_theme_stylebox("fill").duplicate()

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	sanity_bar.value = 0
	sanity_bar.max_value = 11
	while true:
		await get_tree().create_timer(2).timeout
		sanity_bar.value += sanity_increase
		if sanity_bar.value == 2:
			pass

func _input(event):
	if event is InputEventMouseMotion:
		rotation_degrees.y -= event.relative.x * cam_sen
		camera.rotation_degrees.x -= event.relative.y * cam_sen
		camera.rotation_degrees.x = clamp(camera.rotation_degrees.x, -80, 80)
	elif Input.is_action_just_pressed("ui_cancel"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		
func _physics_process(delta):
	var input_2D = Input.get_vector("Left", "Right", "Forward", "Backward")
	var input_3D = Vector3(input_2D.x, 0, input_2D.y)
	var direction = transform.basis * input_3D
	
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	
	velocity.y -= gravity * delta
	
	move_and_slide()
	
