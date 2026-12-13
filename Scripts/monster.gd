extends CharacterBody3D

@onready var jumpscare_ui = $Jumpscare_UI
var current_target: Marker3D
var speed = 3
var waypoints = []
var is_waiting = false

func _ready():
	for waypoint in get_tree().get_nodes_in_group("Waypoints"):
		waypoints.append(waypoint)
		
	print("Waypoints found: ", waypoints.size())
		
	choose_next_waypoint()
	
	print("Current target: ", current_target)

func _on_area_3d_body_entered(body):
	if body.is_in_group("Player"):
		body.cam_shake()
		jumpscare_ui.jumpscare()
		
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
		await get_tree().create_timer(2).timeout
		choose_next_waypoint()
		is_waiting = false
