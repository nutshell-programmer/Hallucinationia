extends CharacterBody3D

var speed = 2
var gravity = 20
var cam_sen = 0.3
@onready var camera = $Camera3D
@onready var heart = $UI/Heart
@onready var raycast = $Camera3D/RayCast3D
@onready var indicator_something = $UI/player_interaction_ui/Indicator2
@onready var panic_minigame = $Panic_Minigame
@onready var collision_shape = $CollisionShape3D
@onready var pill_counter = $"UI/Pill counter/TextureRect"
@onready var bottle_0 = preload("res://PillCounter/bottle_0.png")
@onready var bottle_1 = preload("res://PillCounter/bottle_1.png")
@onready var bottle_2 = preload("res://PillCounter/bottle_2.png")
@onready var bottle_3 = preload("res://PillCounter/bottle_3.png")
@onready var bottle_4 = preload("res://PillCounter/bottle_4.png")
@onready var bottle_5 = preload("res://PillCounter/bottle_5.png")
@onready var jumpscare_ui = $"../monster/Jumpscare_UI"
@onready var player_interaction_ui = $UI/player_interaction_ui
@onready var label = $"UI/Pill counter/Label"
@onready var ambient_sound = $"../Ambient"
@onready var chase_loop = $"../Chase_Loop"
@onready var jumpscare_sound = $"../Jumpscare_SFX"
var pills = 0
var is_crouching = false
var crouch_speed = 1
var tired = false
var insanity = 0.0
var insanity_increase = 0.05 # per second (takes about 3 and a half minutes to hit 11)
var is_in_11 = false
const bob_freq = 2.4
const bob_amp = 0.05
var t_bob = 0.0
var cam_start_pos = Vector3.ZERO
var cam_strength = 0

func _ready():
	cam_start_pos = camera.position
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	indicator_something.visible = false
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
	
func _process(delta):
	if is_in_11 == false:
		insanity = min(insanity + insanity_increase * delta, 11)
		heart.insanity = insanity
	
	if insanity >= 11:
		is_in_11 = true
		speed -= delta
		if speed < 0:
			get_tree().change_scene_to_file("res://game_over_screen.tscn")
			ambient_sound.stop()
	else:
		is_in_11 = false
		
	if cam_strength > 0:
		camera.position.x = randf_range(-cam_strength, cam_strength)
		camera.position.y = randf_range(-cam_strength, cam_strength)
		
		cam_strength = lerp(cam_strength, 0.0, 5.0 * delta)
		
	if pills == 5:
		label.visible = true
	
		
	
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
			
		if object.is_in_group('Couch'):
			indicator_something.visible = true
			if Input.is_action_just_pressed("Interact") and pills == 5:
				get_tree().change_scene_to_file("res://survived_screen.tscn")
				ambient_sound.stop()
		else:
			indicator_something.visible = false
	else:
		indicator_something.visible = false
		
func headbob(time):
	var pos = Vector3.ZERO
	pos.y = sin(time * bob_freq) * bob_amp
	pos.x = cos(time * bob_freq / 2) * bob_amp
	return pos
	
func cam_shake():
	cam_strength = 0.5
		
	


func _on_area_3d_body_entered(body):
	if body == self and is_crouching == false:
		ambient_sound.stop()
		chase_loop.play()
		await get_tree().create_timer(5).timeout
		chase_loop.stop()
		jumpscare_sound.play()
		cam_shake()
		jumpscare_ui.jumpscare()
		heart.visible = false
		player_interaction_ui.visible = false
		pill_counter.visible = false
		await get_tree().create_timer(1.5).timeout
		jumpscare_sound.stop()
		get_tree().change_scene_to_file("res://game_over_screen.tscn")
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		
