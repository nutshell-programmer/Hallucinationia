extends Node3D

@export var key_prompts: Array[Key_Prompt] = []
const calm_increase = 1

var active = false
var calm = 0
var current: Key_Prompt
var event_timer: Timer

@onready var player = $".."
@onready var heart = $"../UI/Heart"
@onready var calmness_bar = $panic_minigame_UI/TextureProgressBar
@onready var prompt_icon = $panic_minigame_UI/TextureRect
@onready var indicator = $"../UI/player_interaction_ui/Indicator"

func _ready():
	player.set_physics_process(true)
	calmness_bar.value = 0
	event_timer = Timer.new()
	event_timer.one_shot = true
	prompt_icon.visible = false
	event_timer.timeout.connect(start_panic)
	add_child(event_timer)
	
	active = false
	calmness_bar.visible = false
	prepare_next()
	

func start_panic():
	active = true
	calm = 0
	calmness_bar.value = 0
	calmness_bar.visible = true
	prompt_icon.visible = true
	indicator.visible = false
	player.set_physics_process(false)
	pick_new_prompt()
	
func prepare_next():
	event_timer.start(randf_range(210, 270))

func pick_new_prompt():
	var next: Key_Prompt = key_prompts.pick_random()
	while key_prompts.size() > 1 and next == current:
		next = key_prompts.pick_random()
	current = next
	prompt_icon.texture = current.key_texture
	
func _unhandled_input(event):
	if not active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == current.key:
			calm += calm_increase
			calmness_bar.value = calm
			if calmness_bar.value >= 10:
				finish_panic()
			else:
				pick_new_prompt()
			
func finish_panic():
	active = false
	calmness_bar.visible = false
	prompt_icon.visible = false
	player.set_physics_process(true)
	player.insanity = max(player.insanity - 5, 0)
	heart.insanity = player.insanity
	indicator.visible = true
	prepare_next()
	
func _process(delta):
	if active == true:
		player.insanity_increase = 0.15
	else:
		player.insanity_increase = 0.05
		
		
