extends StaticBody3D

@export var texture: Texture2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if texture:
			# 1. Create a fresh material specifically for this wall
			var mat: StandardMaterial3D = StandardMaterial3D.new()
			mat.albedo_texture = texture
			
			# 2. Add Triplanar so it doesn't stretch when you resize the box
			mat.uv1_triplanar = true
			mat.uv1_world_triplanar = true # Aligns textures across different walls!
			
			
			# 3. Apply it to the override slot
			$MeshInstance3D.set_material_override(mat)
