extends CharacterBody3D

enum State {Patrol, Wait}

@export var waypoints_parent: Node3D
@export var speed = 3
@export var wait_time = 3

@onready var agent = $NavigationAgent3D

var state: State = State.Patrol
var waypoints: Array[Node] = []
var index = 0
var wait_timer = 0

func _ready():
	waypoints = waypoints_parent.get_children()
	await get_tree().physics_frame
	enter_patrol()
	
func _physics_process(delta):
	match state:
		State.Patrol: update_patrol(delta)
		State.Wait: update_wait(delta)

func enter_patrol():
	state = State.Patrol
	agent.target_position = waypoints[index].global_position
	
func update_patrol(delta):
	if agent.is_navigation_finished():
		enter_wait()
		return
	
	var next_pos = agent.get_next_path_position()
	var direction = next_pos - global_position
	direction.y = 0
	direction = direction.normalized()
	
	velocity = direction * speed
	move_and_slide()
	
	if direction.length() > 0.01:
		look_at(global_position + direction, Vector3.UP)
		
func enter_wait():
	state = State.Wait
	wait_timer = wait_time
	velocity = Vector3.ZERO
	
func update_wait(delta):
	wait_timer -= delta
	if wait_timer <= 0:
		index = (index + 1) % waypoints.size()
		enter_patrol()	
