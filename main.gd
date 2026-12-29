extends Node3D
var player: CharacterBody3D
var camera: Camera3D
var yaw := 0.0
var pitch := -0.15
var move := Vector2.ZERO
var move_id := -1
var look_id := -1
var origin := Vector2.ZERO
var sprint := false
var jump := false
var crouch := false
var avatar: Node3D
var legs: Array[Node3D] = []
var phase := 0.0
func box(parent: Node3D, pos: Vector3, size: Vector3, color: Color, solid := false) -> MeshInstance3D:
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
		mesh.create_trimesh_collision()
	return mesh
func _ready():
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	env.environment.sky = sky
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	add_child(env)
	var sun := DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-55,-30,0)
	sun.shadow_enabled = true
	box(self,Vector3(0,-0.5,0),Vector3(200,1,200),Color(0.25,0.34,0.18),true)
	var rng := RandomNumberGenerator.new()
	rng.seed = 72
	for i in range(35):
		var p := Vector3(rng.randf_range(-85,85),0,rng.randf_range(-85,85))
		if p.length() < 12: continue
		box(self,p+Vector3.UP*2,Vector3(5,4,6),Color(0.48,0.43,0.36),true)
		box(self,p+Vector3.UP*4.2,Vector3(5.5,0.4,6.5),Color(0.23,0.22,0.21),true)
	player = CharacterBody3D.new()
	add_child(player)
	player.position = Vector3(0,1,0)
	var col := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.height = 1.8
	capsule.radius = 0.32
	col.shape = capsule
	player.add_child(col)
	avatar = Node3D.new()
	player.add_child(avatar)
	box(avatar,Vector3(0,0.23,0),Vector3(0.55,0.65,0.32),Color(0.25,0.29,0.18))
	box(avatar,Vector3(0,0.72,0),Vector3(0.32,0.32,0.32),Color(0.62,0.44,0.32))
	for side in [-1,1]:
		var leg := Node3D.new()
		avatar.add_child(leg)
		leg.position = Vector3(side*0.15,-0.1,0)
		box(leg,Vector3(0,-0.36,0),Vector3(0.24,0.72,0.25),Color(0.18,0.22,0.14))
		legs.append(leg)
		box(avatar,Vector3(side*0.39,0.12,0),Vector3(0.18,0.65,0.2),Color(0.25,0.29,0.18))
	camera = Camera3D.new()
	add_child(camera)
	camera.current = true
	camera.position = Vector3(0,3,5)
	var ui := CanvasLayer.new()
	add_child(ui)
	var label := Label.new()
	ui.add_child(label)
	label.position = Vector2(24,20)
	label.text = "BATTLE ZONE  |  MOVEMENT TEST"
	label.add_theme_font_size_override("font_size",24)
	for entry in [["RUN",0],["JUMP",1],["CROUCH",2]]:
		var b := Button.new()
		ui.add_child(b)
		b.text = entry[0]
		b.position = Vector2(1080,420+entry[1]*80)
		b.size = Vector2(170,70)
		match entry[1]:
			0:
				b.toggle_mode = true
				b.toggled.connect(func(v): sprint = v)
			1: b.pressed.connect(func(): jump = true)
			2:
				b.toggle_mode = true
				b.toggled.connect(func(v): crouch = v)
func _unhandled_input(event):
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < get_viewport().get_visible_rect().size.x*0.45 and move_id == -1:
				move_id = event.index
				origin = event.position
			elif look_id == -1:
				look_id = event.index
		else:
			if event.index == move_id:
				move_id = -1
				move = Vector2.ZERO
			if event.index == look_id: look_id = -1
	if event is InputEventScreenDrag:
		if event.index == move_id: move = ((event.position-origin)/90.0).limit_length()
		if event.index == look_id:
			yaw -= event.relative.x*0.004
			pitch = clampf(pitch-event.relative.y*0.004,-0.65,0.35)
func _physics_process(dt):
	var direction := Basis(Vector3.UP,yaw)*Vector3(move.x,0,move.y)
	var speed := 2.0 if crouch else (7.0 if sprint else 4.0)
	player.velocity.x = move_toward(player.velocity.x,direction.x*speed,dt*18)
	player.velocity.z = move_toward(player.velocity.z,direction.z*speed,dt*18)
	if not player.is_on_floor(): player.velocity.y -= 20*dt
	elif jump: player.velocity.y = 6
	jump = false
	player.move_and_slide()
	if direction.length()>0.1:
		avatar.rotation.y = lerp_angle(avatar.rotation.y,atan2(-direction.x,-direction.z),dt*12)
	phase += Vector2(player.velocity.x,player.velocity.z).length()*dt*3
	for i in range(legs.size()):
		legs[i].rotation.x = sin(phase+i*PI)*minf(direction.length(),1)*0.6
	avatar.scale.y = lerpf(avatar.scale.y,0.72 if crouch else 1.0,dt*10)
	var target := player.position+Vector3.UP*0.7
	var offset := Basis(Vector3.UP,yaw)*Vector3(0.65,1.3+sin(-pitch)*4,4.5*cos(pitch))
	camera.position = camera.position.lerp(target+offset,1-exp(-dt*12))
	camera.look_at(target+Basis(Vector3.UP,yaw)*Vector3(0,0,-2))
