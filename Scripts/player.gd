extends CharacterBody3D

var speed = 2
var gravity = 20
var cam_sen = 0.3
@onready var camera = $Camera3D
@onready var heart = $UI/Heart
@onready var raycast = $Camera3D/RayCast3D
@onready var indicator_something = $UI/player_interaction_ui/Indicator2
@onready var panic_minigame = $Panic_Minigame
@onready var stamina_bar = $Stamina_Interface/ProgressBar
@onready var collision_shape = $CollisionShape3D
@onready var pill_counter = $"UI/Pill counter/TextureRect"
@onready var bottle_0 = preload("res://PillCounter/bottle_0.png")
@onready var bottle_1 = preload("res://PillCounter/bottle_1.png")
@onready var bottle_2 = preload("res://PillCounter/bottle_2.png")
@onready var bottle_3 = preload("res://PillCounter/bottle_3.png")
@onready var bottle_4 = preload("res://PillCounter/bottle_4.png")
@onready var bottle_5 = preload("res://PillCounter/bottle_5.png")
var pills = 0
var is_crouching = false
var crouch_speed = 1
var stamina_drain = 10
var stamina_regen = 10
var can_start_timer = false
var timer = 0.5
var sprint_speed = 4
var tired = false
var insanity = 0.0
var insanity_increase = 0.05 # per second (takes about 3 and a half minutes to hit 11)
var is_in_11 = false
var is_sprinting: bool
const bob_freq = 2.4
const bob_amp = 0.05
var t_bob = 0.0
var cam_start_pos = Vector3.ZERO
var cam_strength = 0

func _ready():
	cam_start_pos = camera.position
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	indicator_something.visible = false
	stamina_bar.visible = false
	stamina_bar.value = 100
	is_crouching = false
	pill_counter.texture = bottle_0
	cam_strength = 0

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
	var fill = stamina_bar.get_theme_stylebox("fill").duplicate()
	
	if stamina_bar.value <= 0:
		tired = true
		fill.bg_color = Color.RED
		stamina_bar.add_theme_stylebox_override("fill", fill) 
		
	
	if Input.is_action_pressed("Sprint") and input_2D != Vector2.ZERO and stamina_bar.value > 0 and tired == false and is_crouching == false:
		is_sprinting = true
		speed = sprint_speed
		stamina_bar.value -= stamina_drain * delta
		can_start_timer = false
		timer = 0.5
		stamina_bar.visible = true
	else:
		is_sprinting = false
		speed = 2
		can_start_timer = true
		if can_start_timer == true:
			timer -= delta
			if timer <= 0:
				stamina_bar.value += stamina_regen * delta
				if stamina_bar.value >= 100:
					stamina_bar.visible = false
					tired = false
					fill.bg_color = Color.GREEN
					stamina_bar.add_theme_stylebox_override("fill", fill) 
					
	if Input.is_action_pressed("Crouch"):
		is_crouching = true
		collision_shape.shape.height = 0.5
	else:
		is_crouching = false
		collision_shape.shape.height = 2
		
	if is_crouching == false:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = direction.x * crouch_speed
		velocity.z = direction.z * crouch_speed
	
	velocity.y -= gravity * delta
	
	move_and_slide()
	
	if get_slide_collision_count() > 0:
		print("Collision detected!")
	
func _process(delta):
	if is_in_11 == false:
		insanity = min(insanity + insanity_increase * delta, 11)
		heart.insanity = insanity
	
	if insanity >= 11:
		is_in_11 = true
	else:
		is_in_11 = false
		
	if cam_strength > 0:
		camera.position.x = randf_range(-cam_strength, cam_strength)
		camera.position.y = randf_range(-cam_strength, cam_strength)
		
		cam_strength = lerp(cam_strength, 0.0, 5.0 * delta)
		
	
	var flat_speed = Vector2(velocity.x, velocity.z).length()
	var target_pos = cam_start_pos
	if is_on_floor() and flat_speed > 0.1:
		t_bob += delta * flat_speed
		target_pos += headbob(t_bob)
		camera.position = camera.position.lerp(target_pos, delta * 10)
		
	if raycast.is_colliding():
		var object = raycast.get_collider()
		
		if object.get_parent().is_in_group("Pickables"):
			if panic_minigame.active == true:
					indicator_something.visible = false
			else:
				indicator_something.visible = true
				if Input.is_action_just_pressed("Interact"):
					object.get_parent().queue_free()
					pills += 1
					insanity = max(insanity - 2, 0)
					heart.insanity = insanity
					
					if pills == 1:
						pill_counter.texture = bottle_1
					elif pills == 2:
						pill_counter.texture = bottle_2
					elif pills == 3:
						pill_counter.texture = bottle_3
					elif pills == 4:
						pill_counter.texture = bottle_4
					elif pills == 5:
						pill_counter.texture = bottle_5
				
		else:
			indicator_something.visible = false
	else:
		indicator_something.visible = false
		
func headbob(time):
	var pos = Vector3.ZERO
	pos.y = sin(time * bob_freq) * bob_amp
	pos.x = cos(time * bob_freq / 2) * bob_amp
	if is_sprinting:
		pos *= 1.5
	return pos
	
func cam_shake():
	cam_strength = 0.5
		
	
