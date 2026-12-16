extends Node3D

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color(0.12, 0.18, 0.28))

	var cl := CanvasLayer.new()
	add_child(cl)

	var lbl := Label.new()
	lbl.text = "Fighter Arena - يعمل بنجاح!"
	lbl.position = Vector2(40, 40)
	lbl.add_theme_font_size_override("font_size", 32)
	lbl.modulate = Color(1.0, 0.9, 0.2)
	cl.add_child(lbl)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, 35, 0)
	sun.shadow_enabled = false
	add_child(sun)

	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(4.0, 0.5, 4.0)
	mi.mesh = bm
	add_child(mi)

	var cam := Camera3D.new()
	cam.position = Vector3(0, 2.5, 6.0)
	add_child(cam)
	cam.current = true
	cam.look_at(Vector3.ZERO, Vector3.UP)
