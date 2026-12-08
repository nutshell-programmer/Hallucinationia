extends Node3D

@export var key_prompts: Array[Key_Prompt] = []
const calm_increase = 1

var active = false
var calm = 0
var current: Key_Prompt
var event_timer: Timer

@onready var player = $".."
@onready var calmness_bar = $panic_minigame_UI/ProgressBar

func _ready():
	event_timer = Timer.new()
	event_timer.one_shot = true
	
	calmness_bar.visible = false
	prepare_next()
	
	event_timer.timeout.connect(start_panic)

func start_panic():
	active = true
	calm = 0
	calmness_bar.value = 0
	calmness_bar.visible = true
	player.set_physics_process(false)
	
func prepare_next():
	event_timer.start(randf_range(2, 4))

func pick_new_prompt():
	var next: Key_Prompt = key_prompts.pick_random()
	while key_prompts.size() > 1 and next == current:
		next = key_prompts.pick_random()
	current = next
	
func _unhandled_input(event):
	if not active:
		return
	if event is InputEventKey and event.pressed() and not event.echo():
		if event.keycode == current.key:
			calm += calm_increase
			calmness_bar.value = calm
			if calmness_bar.value >= 11:
				finish_panic()
			else:
				pick_new_prompt()
			
func finish_panic():
	active = false
	calmness_bar.visible = false
	player.set_physics_process(true)
	
