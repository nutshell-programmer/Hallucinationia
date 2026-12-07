extends CharacterBody3D

var speed = 5
var gravity = 20
var cam_sen = 0.3
@onready var camera = $Camera3D

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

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
