@tool
extends EditorScript
			
func _run():
	var house = get_editor_interface().get_edited_scene_root()
	
	if house == null:
		return
	
	var count = generate_collision(house)
	print("Generated collision for ", count, "meshes.")


func generate_collision(node):
	var count = 0
	
	if node is MeshInstance3D and node.mesh != null and node.is_in_group("Enviroment_Collision"):
		var already_has_collision = false
		
		for child in node.get_children():
			if child is StaticBody3D:
				already_has_collision = true
				
		if not already_has_collision:
			node.create_trimesh_collision()
			count += 1
			
	for child in node.get_children():
		count += generate_collision(child)
		
	return count
	
	
