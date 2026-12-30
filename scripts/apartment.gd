extends Node3D
const Avatar = preload("res://scripts/avatar.gd")
var player: Node3D
var partner: Node3D
var child: Node3D
var camera: Camera3D
var sun: DirectionalLight3D
var room_light: OmniLight3D
var environment: Environment
var moving: Dictionary = {}
var wood: StandardMaterial3D
var wall: StandardMaterial3D
var white: StandardMaterial3D
var navy: StandardMaterial3D
var metal: StandardMaterial3D
var glass: StandardMaterial3D
var fabric: StandardMaterial3D
var plant: StandardMaterial3D
var floor_root: Node3D
var furniture: Node3D
var beach_root: Node3D

func mat(hex: String, roughness: float = 0.85) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(hex)
	m.roughness = roughness
	return m

func box(parent: Node3D, pos: Vector3, size: Vector3, material: Material, rot_y: float = 0.0) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var m := BoxMesh.new()
	m.size = size
	n.mesh = m
	n.position = pos
	n.rotation.y = rot_y
	n.material_override = material
	parent.add_child(n)
	return n

func sphere(parent: Node3D, pos: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var m := SphereMesh.new()
	m.radius = 0.5
	m.height = 1.0
	m.radial_segments = 12
	m.rings = 6
	n.mesh = m
	n.position = pos
	n.scale = size
	n.material_override = material
	parent.add_child(n)
	return n

func cylinder(parent: Node3D, pos: Vector3, radius: float, height: float, material: Material, taper: float = 1.0) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var m := CylinderMesh.new()
	m.top_radius = radius*taper
	m.bottom_radius = radius
	m.height = height
	m.radial_segments = 16
	n.mesh = m
	n.position = pos
	n.material_override = material
	parent.add_child(n)
	return n

func build() -> void:
	wood = mat("#9c795b")
	wall = mat("#e4ddd1")
	white = mat("#f4f0e8")
	navy = mat("#3e5569")
	metal = mat("#54616a",0.32)
	glass = mat("#a6cbd0",0.22)
	fabric = mat("#799eae")
	plant = mat("#527f66")
	var dark_wood := mat("#594b43")
	var stone := mat("#c3c9c5")
	var pale_wood := mat("#c2a483")
	var tile := mat("#dbdedb")
	var floor_low := mat("#8c9aa1")
	var trim := mat("#e9e5dc")
	var world_environment := WorldEnvironment.new()
	environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#d4dfe1")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#f5e8df")
	environment.ambient_light_energy = 0.83
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_environment.environment = environment
	add_child(world_environment)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-54,-35,0)
	sun.light_color = Color("#fff2df")
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 18.0
	add_child(sun)
	room_light = OmniLight3D.new()
	room_light.position = Vector3(0,4,0)
	room_light.omni_range = 11.0
	room_light.light_color = Color("#ffd3a1")
	room_light.light_energy = 0.0
	add_child(room_light)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 14.3
	camera.position = Vector3(11.0,12.9,15.5)
	add_child(camera)
	camera.look_at(Vector3(0,0.8,0))
	camera.h_offset = -1.10
	camera.current = true
	floor_root = Node3D.new()
	add_child(floor_root)
	furniture = Node3D.new()
	add_child(furniture)
	box(floor_root,Vector3(0,-0.30,0.38),Vector3(12.7,0.62,9.9),floor_low)
	box(floor_root,Vector3(0,-0.015,0),Vector3(12.4,0.06,8.4),dark_wood)
	# Plank pattern with subtle color variation; seams are actual 3D edges.
	var plank_mats: Array[Material] = [mat("#c5a887"),mat("#cdb294"),mat("#bda080"),mat("#c8a98c")]
	for i in range(28):
		box(floor_root,Vector3(-5.99+i*0.445,0.025,0),Vector3(0.438,0.045,8.34),plank_mats[i%4])
	# Kitchen and bathroom use contrasting stone tiles.
	box(floor_root,Vector3(-3.55,0.064,-2.88),Vector3(5.1,0.025,2.38),stone)
	box(floor_root,Vector3(4.05,0.067,-2.83),Vector3(4.24,0.03,2.5),tile)
	for i in range(8):
		box(floor_root,Vector3(2.13+i*0.53,0.085,-2.83),Vector3(0.018,0.006,2.5),floor_low)
	for i in range(4):
		box(floor_root,Vector3(4.03,0.085,-3.77+i*0.62),Vector3(4.24,0.006,0.018),floor_low)
	# Two cutaway walls, continuous windows, low partitions rather than occluding gameplay.
	box(furniture,Vector3(-6.13,1.38,0),Vector3(0.18,2.75,8.4),wall)
	box(furniture,Vector3(0,1.38,-4.15),Vector3(12.35,2.75,0.18),wall)
	box(furniture,Vector3(-6.01,0.17,0),Vector3(0.07,0.22,8.25),trim)
	box(furniture,Vector3(0,0.17,-4.03),Vector3(12.1,0.22,0.07),trim)
	box(furniture,Vector3(1.85,0.72,-2.87),Vector3(0.13,1.40,2.55),wall)
	box(furniture,Vector3(1.85,0.50,2.77),Vector3(0.13,0.95,2.65),wall)
	box(furniture,Vector3(4.8,0.68,-1.43),Vector3(2.65,1.28,0.12),wall)
	# Japanese apartment window panels with skyline relief.
	var city := mat("#8faab6")
	var sky := mat("#bfdce7")
	box(furniture,Vector3(-5.99,1.66,1.15),Vector3(0.035,1.55,4.10),sky)
	for i in range(7):
		var offset := -0.62+i*0.58
		box(furniture,Vector3(-5.95,1.27+float(i%3)*0.09,offset),Vector3(0.045,0.65+float(i%3)*0.18,0.32),city)
	for z in [-0.92,0.45,1.82,3.19]:
		box(furniture,Vector3(-5.90,1.66,z),Vector3(0.10,1.64,0.065),white)
	for y in [0.86,1.65,2.46]:
		box(furniture,Vector3(-5.90,y,1.14),Vector3(0.10,0.06,4.22),white)
	box(furniture,Vector3(3.91,1.82,-4.02),Vector3(3.44,1.18,0.045),glass)
	for x in [2.2,3.91,5.62]:
		box(furniture,Vector3(x,1.82,-3.96),Vector3(0.07,1.22,0.07),white)
	for y in [1.22,2.43]:
		box(furniture,Vector3(3.91,y,-3.96),Vector3(3.5,0.07,0.07),white)
	# Living room. Sofa open to aisle, narrow TV console, textured rug.
	box(furniture,Vector3(-4.0,0.09,2.11),Vector3(3.30,0.035,2.74),mat("#b4c4c0"))
	for i in range(7):
		box(furniture,Vector3(-5.45+i*0.44,0.115,2.11),Vector3(0.025,0.006,2.60),mat("#d0d8ce"))
	box(furniture,Vector3(-4.13,0.30,3.02),Vector3(2.85,0.48,0.92),navy)
	box(furniture,Vector3(-4.13,0.83,3.39),Vector3(2.91,0.89,0.25),fabric)
	for x in [-5.56,-2.70]:
		box(furniture,Vector3(x,0.53,3.03),Vector3(0.23,0.62,0.94),fabric)
	for x in [-4.98,-4.13,-3.28]:
		box(furniture,Vector3(x,0.58,2.99),Vector3(0.81,0.19,0.74),mat("#9eb7bf"))
		box(furniture,Vector3(x,0.88,3.25),Vector3(0.80,0.62,0.25),fabric)
	box(furniture,Vector3(-5.18,0.91,3.11),Vector3(0.40,0.44,0.18),mat("#d4a47f"),0.14)
	box(furniture,Vector3(-3.07,0.90,3.15),Vector3(0.38,0.40,0.16),mat("#eee1cc"),-0.17)
	# Coffee table shifted away from the travel corridor.
	box(furniture,Vector3(-4.78,0.44,1.74),Vector3(1.10,0.11,0.67),pale_wood)
	for x in [-5.22,-4.34]:
		for z in [1.5,1.98]:
			box(furniture,Vector3(x,0.23,z),Vector3(0.07,0.39,0.07),dark_wood)
	box(furniture,Vector3(-4.83,0.51,1.72),Vector3(0.30,0.06,0.22),mat("#5f8299"))
	box(furniture,Vector3(-4.82,0.55,1.72),Vector3(0.27,0.02,0.19),white)
	cylinder(furniture,Vector3(-4.38,0.56,1.76),0.078,0.18,white)
	box(furniture,Vector3(-4.28,0.26,-0.67),Vector3(2.73,0.42,0.48),pale_wood)
	for x in [-5.10,-4.28,-3.45]:
		box(furniture,Vector3(x,0.24,-0.40),Vector3(0.79,0.29,0.035),white)
		box(furniture,Vector3(x+0.25,0.24,-0.365),Vector3(0.05,0.055,0.045),metal)
	box(furniture,Vector3(-4.28,1.04,-0.79),Vector3(2.12,1.15,0.10),mat("#252e38",0.4))
	var screen_m := mat("#365b77",0.20)
	screen_m.emission_enabled = true
	screen_m.emission = Color("#365b77")
	screen_m.emission_energy_multiplier = 0.18
	box(furniture,Vector3(-4.28,1.04,-0.73),Vector3(1.98,1.00,0.035),screen_m)
	box(furniture,Vector3(-4.28,0.48,-0.67),Vector3(0.67,0.06,0.32),metal)
	# Kitchen row: cabinetry, sink, burners, handles, fridge.
	for i in range(5):
		var x := -5.47+i*0.8
		box(furniture,Vector3(x,0.51,-3.63),Vector3(0.76,0.88,0.89),mat("#d1d8d2"))
		box(furniture,Vector3(x,0.50,-3.16),Vector3(0.70,0.76,0.045),white)
		box(furniture,Vector3(x,0.79,-3.105),Vector3(0.22,0.035,0.04),metal)
		box(furniture,Vector3(x,1.95,-3.83),Vector3(0.76,0.68,0.50),pale_wood)
		box(furniture,Vector3(x,1.95,-3.56),Vector3(0.70,0.62,0.045),white)
	box(furniture,Vector3(-3.87,0.99,-3.61),Vector3(4.12,0.105,1.01),dark_wood)
	box(furniture,Vector3(-5.27,1.05,-3.62),Vector3(0.78,0.05,0.57),metal)
	box(furniture,Vector3(-5.27,1.07,-3.62),Vector3(0.62,0.05,0.42),mat("#718185",0.24))
	cylinder(furniture,Vector3(-5.26,1.18,-3.91),0.045,0.22,metal)
	box(furniture,Vector3(-5.26,1.28,-3.79),Vector3(0.075,0.06,0.28),metal)
	box(furniture,Vector3(-3.22,1.06,-3.62),Vector3(0.9,0.055,0.65),mat("#343b43"))
	for x in [-3.47,-2.97]:
		for z in [-3.80,-3.45]:
			cylinder(furniture,Vector3(x,1.11,z),0.13,0.04,metal)
	cylinder(furniture,Vector3(-3.47,1.22,-3.80),0.15,0.22,mat("#aebdc3",0.27))
	box(furniture,Vector3(-0.96,1.08,-3.66),Vector3(0.96,2.09,0.88),mat("#c3d2d7",0.33))
	box(furniture,Vector3(-0.96,0.77,-3.19),Vector3(0.88,1.23,0.07),white)
	box(furniture,Vector3(-0.96,1.80,-3.19),Vector3(0.88,0.55,0.07),white)
	box(furniture,Vector3(-1.28,0.93,-3.10),Vector3(0.05,0.42,0.06),metal)
	box(furniture,Vector3(-1.28,1.79,-3.10),Vector3(0.05,0.30,0.06),metal)
	# Small dining nook at far end, clear main aisle.
	box(furniture,Vector3(-0.35,0.80,-1.78),Vector3(1.10,0.10,1.0),pale_wood)
	for x in [-0.74,0.04]:
		for z in [-2.13,-1.43]:
			box(furniture,Vector3(x,0.40,z),Vector3(0.075,0.78,0.075),wood)
	for x in [-1.05,0.35]:
		box(furniture,Vector3(x,0.47,-1.78),Vector3(0.42,0.10,0.43),navy)
		box(furniture,Vector3(x+(-0.17 if x<0 else 0.17),0.77,-1.78),Vector3(0.07,0.62,0.44),pale_wood)
		for z in [-1.94,-1.62]:
			box(furniture,Vector3(x,0.23,z),Vector3(0.05,0.43,0.05),wood)
	# Bedroom: low headboard, layered bedding, nightstands, wardrobe.
	box(furniture,Vector3(4.35,0.085,2.56),Vector3(3.1,0.035,3.0),mat("#d5c0af"))
	box(furniture,Vector3(4.48,0.28,2.74),Vector3(2.32,0.43,2.65),dark_wood)
	box(furniture,Vector3(4.48,0.60,2.74),Vector3(2.21,0.28,2.48),white)
	box(furniture,Vector3(4.48,0.81,3.92),Vector3(2.36,1.43,0.18),wood)
	box(furniture,Vector3(4.48,0.78,2.42),Vector3(2.22,0.08,1.82),mat("#8ba6b7"))
	box(furniture,Vector3(4.48,0.76,1.64),Vector3(2.24,0.23,0.22),mat("#6e8fa1"))
	for x in [3.93,5.03]:
		box(furniture,Vector3(x,0.85,3.46),Vector3(0.91,0.22,0.48),mat("#f4eee8"))
		box(furniture,Vector3(x,0.85,3.27),Vector3(0.85,0.12,0.14),mat("#d8e1e2"))
	box(furniture,Vector3(3.05,0.33,3.54),Vector3(0.57,0.62,0.68),pale_wood)
	box(furniture,Vector3(3.05,0.58,3.19),Vector3(0.49,0.29,0.045),white)
	box(furniture,Vector3(3.05,0.60,3.145),Vector3(0.12,0.04,0.04),metal)
	cylinder(furniture,Vector3(3.06,0.74,3.52),0.15,0.08,metal)
	cylinder(furniture,Vector3(3.06,0.91,3.52),0.025,0.31,metal)
	cylinder(furniture,Vector3(3.06,1.12,3.52),0.19,0.27,mat("#f0d4ac"),0.72)
	box(furniture,Vector3(5.83,1.03,0.38),Vector3(0.65,2.04,1.48),pale_wood)
	for z in [-0.01,0.77]:
		box(furniture,Vector3(5.47,1.03,z),Vector3(0.07,1.91,0.70),white)
		box(furniture,Vector3(5.405,1.06,z+0.22),Vector3(0.04,0.30,0.045),metal)
	# Bathroom vanity, ceramic fixtures, shower enclosure.
	box(furniture,Vector3(3.17,0.45,-3.7),Vector3(1.42,0.82,0.73),navy)
	box(furniture,Vector3(3.17,0.89,-3.7),Vector3(1.47,0.11,0.77),white)
	sphere(furniture,Vector3(3.17,0.95,-3.67),Vector3(0.62,0.17,0.45),white)
	cylinder(furniture,Vector3(3.17,1.08,-3.97),0.039,0.2,metal)
	box(furniture,Vector3(3.17,1.50,-4.015),Vector3(1.0,0.74,0.065),glass)
	box(furniture,Vector3(5.41,0.12,-3.03),Vector3(1.44,0.17,1.92),white)
	box(furniture,Vector3(4.70,0.95,-3.03),Vector3(0.035,1.65,1.92),glass)
	for z in [-3.97,-2.1]:
		box(furniture,Vector3(4.66,0.96,z),Vector3(0.06,1.73,0.06),metal)
	box(furniture,Vector3(5.42,1.78,-3.87),Vector3(0.30,0.07,0.28),metal)
	box(furniture,Vector3(5.42,1.57,-3.94),Vector3(0.045,0.42,0.045),metal)
	box(furniture,Vector3(2.63,0.55,-2.14),Vector3(0.52,0.70,0.25),white)
	sphere(furniture,Vector3(2.63,0.38,-1.83),Vector3(0.55,0.47,0.70),white)
	sphere(furniture,Vector3(2.63,0.58,-1.84),Vector3(0.49,0.08,0.58),tile)
	# Balcony paving, low rail with metal uprights and a pair of plants.
	box(floor_root,Vector3(-2.95,0.04,4.56),Vector3(6.2,0.16,1.13),stone)
	for x in [-5.85,-4.85,-3.85,-2.85,-1.85,-0.85]:
		box(furniture,Vector3(x,0.49,5.03),Vector3(0.07,0.92,0.07),metal)
	box(furniture,Vector3(-3.02,0.95,5.03),Vector3(6.0,0.075,0.10),metal)
	box(furniture,Vector3(-3.02,0.45,5.03),Vector3(6.0,0.07,0.07),metal)
	plant_pot(Vector3(-5.67,0,4.67),0.40)
	plant_pot(Vector3(0.50,0,3.71),0.48)
	plant_pot(Vector3(-5.73,0,0.26),0.45)
	# Wall art and personal objects.
	for x in [-0.00,0.85]:
		box(furniture,Vector3(x,1.99,-4.01),Vector3(0.68,0.82,0.07),wood)
		box(furniture,Vector3(x,1.99,-3.96),Vector3(0.59,0.73,0.045),white)
		box(furniture,Vector3(x,2.02,-3.93),Vector3(0.44,0.36,0.025),mat("#90b5b8"))
		box(furniture,Vector3(x,1.79,-3.93),Vector3(0.44,0.08,0.025),mat("#d1b49b"))
	# Floor boundaries remain open visually; activity waypoints stay inside the floor.
	box(floor_root,Vector3(6.16,0.15,0),Vector3(0.14,0.29,8.4),trim)
	box(floor_root,Vector3(2.98,0.15,4.15),Vector3(6.30,0.29,0.15),trim)
	spawn_people(false,"Rumah","Rumah")
	beach_root = Node3D.new()
	add_child(beach_root)
	build_beach()
	beach_root.visible = false

func build_beach() -> void:
	var sand := mat("#e6cf9f")
	var sea := mat("#3f9db8",0.32)
	var foam := mat("#d9f2ef",0.45)
	var palm := mat("#557b58")
	var trunk := mat("#92704e")
	var towel := mat("#6d91b6")
	box(beach_root,Vector3(0,-0.30,0),Vector3(25,0.55,19),sand)
	box(beach_root,Vector3(0,-0.18,-9.5),Vector3(25,0.28,7.5),sea)
	for i in range(9):
		var x := -10.0 + float(i) * 2.5
		box(beach_root,Vector3(x,-0.025,-5.65 + sin(float(i))*0.18),Vector3(2.1,0.025,0.055),foam)
	# A few low-cost palms and a shaded picnic spot make this a separate location.
	for x in [-8.0,7.5]:
		cylinder(beach_root,Vector3(x,1.55,2.9),0.18,3.3,trunk,0.82)
		for i in range(6):
			var a := float(i) * TAU / 6.0
			var leaf := sphere(beach_root,Vector3(x+cos(a)*0.78,3.05,2.9+sin(a)*0.78),Vector3(0.90,0.12,0.24),palm)
			leaf.rotation.y = a
	box(beach_root,Vector3(-5.4,0.015,1.7),Vector3(2.4,0.035,1.5),towel,0.18)
	cylinder(beach_root,Vector3(5.0,1.55,1.7),0.055,3.1,mat("#54616a",0.32))
	var canopy := sphere(beach_root,Vector3(5.0,2.9,1.7),Vector3(1.65,0.22,1.65),mat("#d98c82"))
	canopy.rotation.x = 0.12
	for x in [-2.8,2.8]:
		var rock := sphere(beach_root,Vector3(x,0.06,-4.7),Vector3(0.72,0.16,0.36),mat("#b9b09c"))
		rock.rotation.y = x * 0.2

func set_beach_mode(enabled: bool) -> void:
	if not is_instance_valid(beach_root):
		return
	beach_root.visible = enabled
	floor_root.visible = not enabled
	furniture.visible = not enabled
	if enabled:
		environment.background_color = Color("#a8d6e8")
		environment.ambient_light_color = Color("#f5e6d1")
		environment.ambient_light_energy = 1.0
		sun.light_energy = 1.35
		room_light.light_energy = 0.0
		camera.size = 16.0
	else:
		environment.background_color = Color("#d4dfe1")
		camera.size = 14.3
		set_time(16)
	camera.position = Vector3(11.0,12.9,15.5)
	camera.look_at(Vector3(0,0.8,0))

func plant_pot(p: Vector3, scale_factor: float) -> void:
	cylinder(furniture,p+Vector3(0,0.23,0),0.25,0.44,mat("#b6876d"),1.20)
	cylinder(furniture,p+Vector3(0,0.46,0),0.27,0.04,mat("#554d43"))
	for i in range(9):
		var a := i*2.399
		var v := Vector3(cos(a)*0.23,0.58+(i%4)*0.13,sin(a)*0.23)*scale_factor*2.0
		var leaf := sphere(furniture,p+v+Vector3(0,0.25,0),Vector3(0.24,0.62,0.12)*scale_factor*2.0,plant)
		leaf.rotation = Vector3(sin(a)*0.7, a,cos(a)*0.65)

func spawn_people(female_player: bool, p_outfit: String, q_outfit: String) -> void:
	for tween in moving.values():
		if tween is Tween and tween.is_valid():
			tween.kill()
	for actor in [player,partner,child]:
		if is_instance_valid(actor):
			actor.queue_free()
	moving.clear()
	child = null
	player = Avatar.new()
	partner = Avatar.new()
	add_child(player)
	add_child(partner)
	player.build(female_player)
	partner.build(not female_player)
	player.set_outfit(p_outfit)
	partner.set_outfit(q_outfit)
	player.position = Vector3(-0.70,0.05,1.30)
	partner.position = Vector3(0.06,0.05,1.30)
	player.rotation.y = PI
	partner.rotation.y = PI

func set_time(hour: int) -> void:
	var daylight: bool = hour >= 7 and hour < 18
	sun.light_energy = 1.12 if daylight else 0.18
	environment.ambient_light_color = Color("#f5e8df") if daylight else Color("#9faec9")
	environment.ambient_light_energy = 0.83 if daylight else 0.62
	environment.background_color = Color("#d4dfe1") if daylight else Color("#3d5168")
	room_light.light_energy = 0.0 if daylight else 1.7

func set_child(present: bool) -> void:
	if present and not is_instance_valid(child):
		child = Avatar.new()
		add_child(child)
		child.build(false)
		child.scale = Vector3(0.58,0.58,0.58)
		child.position = Vector3(0.8,0.05,3.0)
		child.rotation.y = PI
		child.set_outfit("Casual")
	elif not present and is_instance_valid(child):
		child.queue_free()
		child = null

func cancel_motion(actor: Node3D) -> void:
	if moving.has(actor) and moving[actor] is Tween and moving[actor].is_valid():
		moving[actor].kill()
	moving.erase(actor)

func walk(actor: Node3D, destination: Vector3, final_pose: String = "idle", facing: float = PI) -> Tween:
	cancel_motion(actor)
	actor.set_pose("walk")
	var route: Array[Vector3] = []
	# Keep traversal in the common corridor; seated/sleeping models stand first.
	var p := actor.position
	if p.z > 1.9 and p.x > 2.1:
		route.append(Vector3(2.45,0.05,1.10))
	elif p.z > 2.0 and p.x < -2.2:
		route.append(Vector3(-2.10,0.05,2.43))
	if destination.z < -1.45 and destination.x < -1.5:
		route.append(Vector3(-1.85,0.05,0.27))
		route.append(Vector3(-1.85,0.05,-2.39))
	elif p.z < -1.45 and p.x < -1.5:
		route.append(Vector3(-1.85,0.05,-2.39))
		route.append(Vector3(-1.85,0.05,0.27))
	if destination.z > 2.0 and destination.x < -2.2:
		route.append(Vector3(-2.10,0.05,2.43))
	elif destination.x>2.1 and destination.z>1.9:
		route.append(Vector3(2.45,0.05,1.10))
	route.append(destination)
	var tween := create_tween()
	moving[actor] = tween
	var origin: Vector3 = p
	for target in route:
		var dist := origin.distance_to(target)
		if dist < 0.06:
			continue
		var direction := target-origin
		var angle := atan2(-direction.x,-direction.z)
		tween.tween_callback(func(): actor.rotation.y=angle)
		tween.tween_property(actor,"position",target,maxf(dist/1.45,0.1)).set_trans(Tween.TRANS_LINEAR)
		origin = target
	tween.tween_callback(func():
		actor.rotation.y=facing
		actor.set_pose(final_pose)
		moving.erase(actor))
	return tween

func pose_pair(pose_name: String) -> float:
	var pp := Vector3(-0.48,0.05,1.2)
	var qp := Vector3(0.10,0.05,1.2)
	var p_pose := "idle" if pose_name=="walk" else pose_name
	var q_pose := p_pose
	var p_face := PI
	var q_face := PI
	match pose_name:
		"talk":
			p_face = -PI/2
			q_face = PI/2
		"hug":
			pp = Vector3(-0.30,0.05,1.13)
			qp = Vector3(0.09,0.05,1.13)
			p_face = -PI/2
			q_face = PI/2
		"tv","sit":
			pp = Vector3(-3.24,0.05,2.60)
			qp = Vector3(-3.95,0.05,2.60)
			p_face = 0
			q_face = 0
		"cook":
			pp = Vector3(-3.03,0.05,-2.65)
			qp = Vector3(-2.20,0.05,-2.65)
			p_face = 0
			q_face = 0
		"sleep":
			pp = Vector3(4.01,0.32,1.86)
			qp = Vector3(4.86,0.32,1.86)
			p_face = PI
			q_face = PI
		"cuddle_sleep":
			pp = Vector3(4.18,0.32,1.95)
			qp = Vector3(4.62,0.32,1.95)
			p_pose = "cuddle_sleep"
			q_pose = "cuddle_sleep"
			p_face = PI
			q_face = PI
		"kiss":
			pp = Vector3(-0.22,0.05,1.18)
			qp = Vector3(0.22,0.05,1.18)
			p_pose = "kiss"
			q_pose = "kiss"
			p_face = -PI/2
			q_face = PI/2
		"beach":
			pp = Vector3(-0.48,0.05,1.12)
			qp = Vector3(0.48,0.05,1.12)
			p_pose = "beach"
			q_pose = "beach"
			p_face = PI
			q_face = PI
		"work":
			pp = Vector3(0.63,0.05,0.45)
			qp = Vector3(-3.30,0.05,2.60)
			q_pose = "tv"
			q_face = 0
		"clean":
			pp = Vector3(-1.15,0.05,1.90)
			qp = Vector3(-0.35,0.05,1.90)
		"wave":
			q_pose = "idle"
	var a := walk(player,pp,p_pose,p_face)
	var b := walk(partner,qp,q_pose,q_face)
	return maxf(a.get_total_elapsed_time(),b.get_total_elapsed_time())

func idle_partner(hour: int) -> void:
	if not is_instance_valid(partner) or moving.has(partner):
		return
	if hour < 11:
		walk(partner,Vector3(-2.73,0.05,-2.6),"cook",0)
	elif hour < 18:
		walk(partner,Vector3(-3.95,0.05,2.60),"tv",0)
	else:
		walk(partner,Vector3(0.54,0.05,2.55),"idle",PI)
