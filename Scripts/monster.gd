extends CharacterBody3D

@onready var jumpscare_ui = $Jumpscare_UI
@onready var heart = $"../player/UI/Heart"
@onready var player_interaction_ui = $"../player/UI/player_interaction_ui"
@onready var pill_counter = $"../player/UI/Pill counter"
@onready var ambient_sound = $"../Ambient"
@onready var jumpscare_sound = $"../Jumpscare_SFX"

var current_target: Marker3D
var speed = 2
var waypoints = []
var is_waiting = false

func _ready():
	for waypoint in get_tree().get_nodes_in_group("Waypoints"):
		waypoints.append(waypoint)
		
	print("Waypoints found: ", waypoints.size())
		
	choose_nearest_waypoint()
	
	print("Current target: ", current_target)

func _on_area_3d_body_entered(body):
	if body.is_in_group("Player"):
		ambient_sound.stop()
		jumpscare_sound.play()
		body.cam_shake()
		jumpscare_ui.jumpscare()
		heart.visible = false
		player_interaction_ui.visible = false
		pill_counter.visible = false
		await get_tree().create_timer(1.5).timeout
		jumpscare_sound.stop()
		get_tree().change_scene_to_file("res://game_over_screen.tscn")
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		
func choose_next_waypoint():
	var new_target = waypoints.pick_random()
	
	while waypoints.size() > 1 and new_target == current_target:
		new_target = waypoints.pick_random()
		
	current_target = new_target
	
	print("New target: ", current_target.name)
	print("Target position: ", current_target.global_position)
	
func _physics_process(delta):
	if current_target == null:
		return
	
	var direction = global_position.direction_to(current_target.global_position)
	
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	
	
	move_and_slide()
	
	var distance = Vector2(global_position.x, global_position.z).distance_to(
	Vector2(current_target.global_position.x, current_target.global_position.z)
	)

	if distance < 0.5 and not is_waiting:
		is_waiting = true
		await get_tree().create_timer(3).timeout
		choose_next_waypoint()
		is_waiting = false
		
func choose_nearest_waypoint():
	var nearest_waypoint = null
	var nearest_distance = INF
	
	for waypoint in get_tree().get_nodes_in_group("Waypoints"):
		var distance = global_position.distance_to(waypoint.global_position)
		
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_waypoint = waypoint
			
	current_target = nearest_waypoint
