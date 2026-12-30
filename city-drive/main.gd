extends Node3D

var car: CharacterBody3D
var camera: Camera3D
var speed := 0.0
var inside := false
var held := {}
var speed_label: Label

func box(parent: Node3D, pos: Vector3, size: Vector3, color: Color, solid := false) -> void:
	var mesh := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = size
	mesh.mesh = shape
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mesh.material_override = mat
	parent.add_child(mesh)
	mesh.position = pos
	if solid:
		var body := StaticBody3D.new()
		parent.add_child(body)
		body.position = pos
		var collider := CollisionShape3D.new()
		var bounds := BoxShape3D.new()
		bounds.size = size
		collider.shape = bounds
		body.add_child(collider)

func _ready() -> void:
	var sun := DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-55, -35, 0)
	sun.shadow_enabled = true
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color(0.45, 0.65, 0.85)
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color.WHITE
	world.environment.ambient_light_energy = 0.65
	add_child(world)
	box(self, Vector3(0,-0.5,0), Vector3(600,1,600), Color(0.15,0.17,0.18), true)
	for i in range(-5,6):
		for j in range(-5,6):
			var h := 8.0 + float(posmod(i*17+j*31, 24))
			box(self, Vector3(i*50+25,h/2,j*50+25), Vector3(30,h,30), Color(0.45,0.48,0.52), true)
			for k in range(5):
				box(self, Vector3(i*50,0.015,j*50+k*10), Vector3(0.16,0.03,4), Color.WHITE)
	car = CharacterBody3D.new()
	add_child(car)
	car.position.y = 0.65
	var collision := CollisionShape3D.new()
	var bounds := BoxShape3D.new()
	bounds.size = Vector3(1.9,1.3,4.3)
	collision.shape = bounds
	car.add_child(collision)
	box(car, Vector3.ZERO, Vector3(1.9,0.65,4.3), Color(0.65,0.04,0.08))
	box(car, Vector3(0,0.55,0.1), Vector3(1.55,0.65,2), Color(0.08,0.14,0.2))
	for x in [-0.96,0.96]:
		for z in [-1.4,1.4]:
			box(car, Vector3(x,-0.2,z), Vector3(0.28,0.65,0.7), Color(0.04,0.04,0.04))
	camera = Camera3D.new()
	car.add_child(camera)
	camera.current = true
	update_camera()
	var layer := CanvasLayer.new()
	add_child(layer)
	var ui := Control.new()
	layer.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	speed_label = Label.new()
	ui.add_child(speed_label)
	speed_label.position = Vector2(24,24)
	speed_label.add_theme_font_size_override("font_size",32)
	make_button(ui,"LEFT","left",Vector2(0.03,0.78))
	make_button(ui,"RIGHT","right",Vector2(0.16,0.78))
	make_button(ui,"BRAKE","brake",Vector2(0.72,0.78))
	make_button(ui,"GAS","gas",Vector2(0.85,0.78))
	var view := Button.new()
	ui.add_child(view)
	view.text = "CAMERA"
	view.position = Vector2(1080,24)
	view.pressed.connect(func(): inside = not inside; update_camera())

func make_button(ui: Control, title: String, key: String, anchor: Vector2) -> void:
	var b := Button.new()
	ui.add_child(b)
	b.text = title
	b.anchor_left = anchor.x
	b.anchor_top = anchor.y
	b.anchor_right = anchor.x
	b.anchor_bottom = anchor.y
	b.custom_minimum_size = Vector2(130,100)
	b.button_down.connect(func(): held[key] = true)
	b.button_up.connect(func(): held[key] = false)

func update_camera() -> void:
	camera.position = Vector3(0,0.95,-0.5) if inside else Vector3(0,3.5,7.5)
	camera.rotation_degrees = Vector3(0,0,0) if inside else Vector3(-14,0,0)

func _physics_process(delta: float) -> void:
	var gas: bool = held.get("gas",false) or Input.is_action_pressed("ui_up")
	var brake: bool = held.get("brake",false) or Input.is_action_pressed("ui_down")
	var left: bool = held.get("left",false) or Input.is_action_pressed("ui_left")
	var right: bool = held.get("right",false) or Input.is_action_pressed("ui_right")
	speed = move_toward(speed, 40.0 if gas else (-7.0 if brake else 0.0), delta*(20.0 if brake else 9.0))
	car.rotate_y((float(left)-float(right))*delta*1.5*clampf(absf(speed)/5.0,0,1)*signf(speed))
	car.velocity = -car.global_transform.basis.z * speed
	car.velocity.y = -1.0
	car.move_and_slide()
	if car.is_on_wall():
		speed *= 0.5
	speed_label.text = "%d km/h" % int(absf(speed)*3.6)
