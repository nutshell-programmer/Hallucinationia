extends AudioStreamPlayer

@onready var mic_indicator = $"../UI/RetroMicrophoneVectorSketchIcon260Nw467759165"
var mic_volume = 0
var capture
var voice_threshold = 0.03
@onready var player = $".."

func _ready():	
	mic_indicator.visible = false
	var bus_index = AudioServer.get_bus_index("Mic Input")
	capture = AudioServer.get_bus_effect(bus_index, 0) as AudioEffectCapture

func _process(delta):
	if Input.is_action_pressed("Push_to_Talk"):
		if not playing:
			play()
			mic_indicator.visible = true
			var frames = capture.get_frames_available()
			
			if frames > 0:
				var audio = capture.get_buffer(frames)
				
				for frame in audio:
					mic_volume = max(mic_volume, frame.length())
				
				print(mic_volume)
				
				if mic_volume > voice_threshold:
					player.insanity = max(player.insanity - 0.03 * delta, 0)
	else:
		if playing:
			stop()
			mic_indicator.visible = false
