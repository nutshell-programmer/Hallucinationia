extends CharacterBody3D

@onready var jumpscare_ui = $Jumpscare_UI

func _on_area_3d_body_entered(body):
	if body.is_in_group("Player"):
		body.cam_shake()
		jumpscare_ui.jumpscare()
