@tool
extends EditorScript
			
func _run():
	var house = get_editor_interface().get_edited_scene_root()
	generate_collision(house)


func generate_collision(node):
	for child in node.get_children():
		if child is MeshInstance3D and child.mesh != null:
			child.create_trimesh_collision()
		else:
			generate_collision(child)
