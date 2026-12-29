extends Node3D
var coins = 100
var wheat = 0
var eggs = 0
var milk = 0
var plots = []
var status: Label
var cam: Camera3D
var last_animal = 0.0
func mesh_box(pos: Vector3, size: Vector3, color: Color, parent: Node3D = null) -> MeshInstance3D:
	var m = MeshInstance3D.new()
	var b = BoxMesh.new()
	b.size = size
	m.mesh = b
	var mat = StandardMaterial3D.new()
	mat.albedo_color = color
	m.material_override = mat
	if parent == null:
		parent = self
	parent.add_child(m)
	m.position = pos
	return m
func _ready():
	var env = WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color.SKY_BLUE
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color.WHITE
	env.environment.ambient_light_energy = 0.8
	add_child(env)
	var sun = DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-55,-35,0)
	sun.shadow_enabled = true
	cam = Camera3D.new()
	add_child(cam)
	cam.position = Vector3(12,19,20)
	cam.look_at(Vector3.ZERO)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 23
	cam.current = true
	mesh_box(Vector3(0,-0.3,0),Vector3(25,0.5,22),Color("82bd48"))
	mesh_box(Vector3(0,0.01,5),Vector3(24,0.08,1.7),Color("e6bd80"))
	mesh_box(Vector3(-7,1.4,-5),Vector3(4,2.8,4),Color("db624a"))
	var roof = mesh_box(Vector3(-7,3,-5),Vector3(4.5,0.4,4.5),Color("783e35"))
	mesh_box(Vector3(-7,0.8,-2.95),Vector3(1.2,1.6,0.1),Color("74452b"))
	for i in range(12):
		var p = Vector3((i%4)*2.2-3.3,0.1,floori(i/4.0)*2.2-4)
		var bed = mesh_box(p,Vector3(1.9,0.2,1.9),Color("92552e"))
		plots.append({"pos":p,"bed":bed,"crop":null,"ready":0.0})
	for i in range(8):
		var x = -10.0 + i*2.7
		mesh_box(Vector3(x,0.9,-9),Vector3(0.4,1.8,0.4),Color("86502c"))
		mesh_box(Vector3(x,2,-9),Vector3(1.7,1.7,1.7),Color("398c39"))
	for i in range(3):
		mesh_box(Vector3(6+i*1.3,0.45,-4),Vector3(0.8,0.8,0.65),Color.WHITE)
		mesh_box(Vector3(6+i*1.3,0.95,-4),Vector3(0.4,0.4,0.4),Color("f4d59c"))
	for i in range(2):
		mesh_box(Vector3(7+i*2,0.85,1),Vector3(1.5,1.1,0.8),Color.WHITE)
		mesh_box(Vector3(7+i*2,1.1,1.5),Vector3(0.6,0.7,0.6),Color("554235"))
	var ui = CanvasLayer.new()
	add_child(ui)
	var panel = VBoxContainer.new()
	ui.add_child(panel)
	panel.position = Vector2(20,15)
	status = Label.new()
	status.add_theme_font_size_override("font_size",26)
	panel.add_child(status)
	for title in ["Sell produce","Collect eggs and milk","Expand farm"]:
		var b = Button.new()
		b.text = title
		b.custom_minimum_size = Vector2(230,55)
		panel.add_child(b)
		b.pressed.connect(action.bind(title))
	refresh()
func refresh():
	status.text = "Happy Farm | Coins: %d | Wheat: %d | Eggs: %d | Milk: %d" % [coins,wheat,eggs,milk]
func action(title):
	if title == "Sell produce":
		coins += wheat*8 + eggs*5 + milk*10
		wheat = 0
		eggs = 0
		milk = 0
	elif title == "Collect eggs and milk":
		if Time.get_ticks_msec()/1000.0 >= last_animal:
			eggs += 3
			milk += 2
			last_animal = Time.get_ticks_msec()/1000.0 + 20
	elif coins >= 80:
		coins -= 80
		var p = Vector3(-8,0.1,2+plots.size()%4)
		var bed = mesh_box(p,Vector3(1.9,0.2,1.9),Color("92552e"))
		plots.append({"pos":p,"bed":bed,"crop":null,"ready":0.0})
	refresh()
func _unhandled_input(event):
	var point: Vector2
	if event is InputEventScreenTouch and event.pressed:
		point = event.position
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		point = event.position
	else:
		return
	var origin = cam.project_ray_origin(point)
	var dir = cam.project_ray_normal(point)
	var hit = origin + dir * ((0.1-origin.y)/dir.y)
	for p in plots:
		if hit.distance_to(p.pos) < 1.0:
			if p.crop == null and coins >= 2:
				coins -= 2
				p.crop = mesh_box(p.pos+Vector3(0,0.3,0),Vector3(0.8,0.5,0.8),Color("70a72d"))
				p.ready = Time.get_ticks_msec()/1000.0+10
			elif p.crop != null and Time.get_ticks_msec()/1000.0 >= p.ready:
				p.crop.queue_free()
				p.crop = null
				wheat += 3
			refresh()
			break
func _process(_delta):
	for p in plots:
		if p.crop != null and Time.get_ticks_msec()/1000.0 >= p.ready:
			p.crop.material_override.albedo_color = Color("efc74c")
			p.crop.scale.y = 2.0
