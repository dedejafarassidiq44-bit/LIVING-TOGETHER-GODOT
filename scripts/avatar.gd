extends Node3D
## Original articulated 3D preview model. Meshes are generated offline at runtime.
## The skeleton-like hierarchy can be replaced by final skinned models without changing activity APIs.
var feminine: bool = false
var model: Node3D
var head_pivot: Node3D
var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var left_elbow: Node3D
var right_elbow: Node3D
var left_knee: Node3D
var right_knee: Node3D
var eye_parts: Array[Node3D] = []
var top_material: StandardMaterial3D
var bottom_material: StandardMaterial3D
var sleeves: Array[MeshInstance3D] = []
var longs: Array[MeshInstance3D] = []
var pose: String = "idle"
var elapsed: float = 0.0
var phase: float = 0.0
var mood: String = "normal"
var skin: StandardMaterial3D
var hair: StandardMaterial3D
var hair_light: StandardMaterial3D
var ink: StandardMaterial3D
var shoe: StandardMaterial3D

func mat(col: Color, rough: float = 0.85) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	return m

func ball(parent: Node3D, p: Vector3, size: Vector3, m: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 16
	mesh.rings = 8
	node.mesh = mesh
	node.position = p
	node.scale = size
	node.rotation = rot
	node.material_override = m
	parent.add_child(node)
	return node

func part(parent: Node3D, p: Vector3) -> Node3D:
	var node := Node3D.new()
	parent.add_child(node)
	node.position = p
	return node

func build(is_feminine: bool) -> void:
	feminine = is_feminine
	phase = 0.65 if feminine else 0.0
	model = part(self,Vector3.ZERO)
	skin = mat(Color("#edc2a6"))
	hair = mat(Color("#35262d") if feminine else Color("#272a32"))
	hair_light = mat(Color("#4d3640") if feminine else Color("#363a45"))
	ink = mat(Color("#24303b"))
	shoe = mat(Color("#273746"))
	top_material = mat(Color("#e9d4c4") if feminine else Color("#8cb4c8"))
	bottom_material = mat(Color("#5e7f92") if feminine else Color("#414e60"))
	var waist := 0.31 if feminine else 0.35
	var shoulder := 0.385 if feminine else 0.445
	# Shoes, articulated legs, hips and distinct fabric layers.
	left_leg = part(model,Vector3(-waist*0.28,0.85,0))
	right_leg = part(model,Vector3(waist*0.28,0.85,0))
	for leg in [left_leg,right_leg]:
		ball(leg,Vector3(0,-0.20,0),Vector3(0.158,0.46,0.17),skin)
		ball(leg,Vector3(0,-0.13,0),Vector3(0.187,0.31,0.195),bottom_material)
		var knee := part(leg,Vector3(0,-0.405,0))
		ball(knee,Vector3(0,-0.17,0),Vector3(0.13,0.39,0.14),skin)
		longs.append(ball(leg,Vector3(0,-0.26,0),Vector3(0.175,0.30,0.185),bottom_material))
		longs.append(ball(knee,Vector3(0,-0.15,0),Vector3(0.155,0.40,0.165),bottom_material))
		ball(knee,Vector3(0,-0.365,-0.045),Vector3(0.17,0.13,0.28),shoe)
		if leg == left_leg:
			left_knee = knee
		else:
			right_knee = knee
	ball(model,Vector3(0,0.89,0),Vector3(waist,0.29,0.22),bottom_material)
	ball(model,Vector3(0,1.17,0),Vector3(shoulder,0.53,0.235),top_material)
	ball(model,Vector3(0,1.00,0),Vector3(waist,0.25,0.215),top_material)
	ball(model,Vector3(0,1.41,0),Vector3(0.13,0.20,0.13),skin)
	var collar := mat(Color("#f5eee1") if feminine else Color("#d7e1e6"))
	ball(model,Vector3(0,1.36,-0.09),Vector3(0.19,0.07,0.08),collar)
	left_arm = part(model,Vector3(-shoulder*0.49,1.35,0))
	right_arm = part(model,Vector3(shoulder*0.49,1.35,0))
	for arm in [left_arm,right_arm]:
		ball(arm,Vector3(0,-0.14,0),Vector3(0.112,0.29,0.123),skin)
		sleeves.append(ball(arm,Vector3(0,-0.06,0),Vector3(0.15,0.19,0.15),top_material))
		var elbow := part(arm,Vector3(0,-0.275,0))
		ball(elbow,Vector3(0,-0.116,0),Vector3(0.085,0.25,0.09),skin)
		ball(elbow,Vector3(0,-0.27,-0.005),Vector3(0.09,0.145,0.075),skin)
		ball(elbow,Vector3(0.041 if arm==left_arm else -0.041,-0.23,-0.008),Vector3(0.041,0.077,0.048),skin)
		if arm == left_arm:
			left_elbow = elbow
		else:
			right_elbow = elbow
	# Facial features, expressive eyes and differentiated hairstyles.
	head_pivot = part(model,Vector3(0,1.555,0))
	var h := 0.31 if feminine else 0.32
	ball(head_pivot,Vector3(0,0.091,0),Vector3(h,0.39,0.293),skin)
	ball(head_pivot,Vector3(0,0.015,-0.012),Vector3(h*0.78,0.21,0.25),skin)
	ball(head_pivot,Vector3(0,0.126,0.035),Vector3(h*1.07,0.397,0.324),hair)
	ball(head_pivot,Vector3(0,0.082,-0.038),Vector3(h*0.94,0.32,0.25),skin)
	for side in [-1,1]:
		ball(head_pivot,Vector3(side*0.151,0.067,0),Vector3(0.057,0.083,0.057),skin)
		var eye := part(head_pivot,Vector3(side*0.066,0.103,-0.157))
		ball(eye,Vector3.ZERO,Vector3(0.079,0.045,0.028),mat(Color("#f8f2ed")))
		ball(eye,Vector3(0,0,-0.013),Vector3(0.038,0.042,0.015),mat(Color("#734e3c") if feminine else Color("#4a697b")))
		ball(eye,Vector3(0,0,-0.021),Vector3(0.021,0.031,0.01),ink)
		ball(eye,Vector3(-0.009,0.012,-0.027),Vector3(0.011,0.012,0.007),mat(Color.WHITE))
		ball(eye,Vector3(0,0.023,-0.006),Vector3(0.083,0.013,0.028),hair)
		eye_parts.append(eye)
		ball(head_pivot,Vector3(side*0.065,0.15,-0.155),Vector3(0.072,0.016,0.025),hair,Vector3(0,0,side*0.11))
		ball(head_pivot,Vector3(side*0.102,0.052,-0.133),Vector3(0.063,0.029,0.018),mat(Color("#e4a395")))
	ball(head_pivot,Vector3(0,0.061,-0.172),Vector3(0.048,0.055,0.049),skin)
	ball(head_pivot,Vector3(0,0.007,-0.155),Vector3(0.084,0.022,0.025),mat(Color("#a96663")))
	ball(head_pivot,Vector3(0,-0.006,-0.149),Vector3(0.057,0.012,0.024),mat(Color("#db9a91")))
	if feminine:
		ball(head_pivot,Vector3(0,0.06,0.13),Vector3(0.34,0.49,0.20),hair)
		for side in [-1,1]:
			ball(head_pivot,Vector3(side*0.149,-0.005,0.025),Vector3(0.105,0.45,0.16),hair,Vector3(0,0,side*0.06))
			ball(head_pivot,Vector3(side*0.147,-0.17,0.048),Vector3(0.12,0.36,0.15),hair_light,Vector3(0,0,-side*0.14))
			ball(head_pivot,Vector3(side*0.168,0.037,-0.021),Vector3(0.021,0.025,0.02),mat(Color("#d5af73")))
		for i in range(5):
			ball(head_pivot,Vector3(-0.108+i*0.051,0.188,-0.126),Vector3(0.085,0.19,0.105),hair_light,Vector3(0.12,0,-0.25+i*0.12))
	else:
		for i in range(5):
			ball(head_pivot,Vector3(-0.112+i*0.055,0.215,-0.085),Vector3(0.112,0.15,0.17),hair_light,Vector3(0.12,0,-0.5+i*0.10))
	set_outfit("Rumah")
	# Rest pose is front-facing along local -Z.
	set_process(true)

func set_outfit(outfit: String) -> void:
	if top_material == null:
		return
	var palette := {
		"Rumah":["#e2ab99","#657b95"] if feminine else ["#82b1cf","#47566a"],
		"Piyama":["#dac0dc","#bfa9d2"] if feminine else ["#8fa6bb","#879aaf"],
		"Casual":["#f1dfca","#6489a2"],
		"Kencan":["#b87382","#33495a"] if feminine else ["#778fa6","#343d4e"],
		"Kerja":["#e6e5df","#394957"],
		"Pesta":["#8b729d","#3f3d52"],
		"Formal":["#e6dcc9","#334052"],
		"Couple":["#87b9a9","#536a75"],
		"Bepergian":["#e7b86f","#596c86"],
		"Pantai":["#75c9cc","#d5b799"]
	}
	var colors: Array = palette.get(outfit,palette["Rumah"])
	top_material.albedo_color = Color(colors[0])
	bottom_material.albedo_color = Color(colors[1])
	for sleeve in sleeves:
		sleeve.visible = not (feminine and outfit in ["Rumah","Pantai","Casual"])
	for piece in longs:
		piece.visible = not (outfit == "Pantai" or (feminine and outfit == "Rumah"))

func set_pose(new_pose: String) -> void:
	pose = new_pose

func set_mood(new_mood: String) -> void:
	mood = new_mood

func _process(delta: float) -> void:
	if model == null:
		return
	elapsed += delta
	var t := elapsed+phase
	var blend := minf(delta*9.0,1.0)
	var gait := sin(t*5.8)
	var body_y := sin(t*2.4)*0.013
	var root_rot := Vector3.ZERO
	var a := Vector3(0,0,-0.13)
	var b := Vector3(0,0,0.13)
	var le := Vector3(-0.13,0,0)
	var re := Vector3(-0.13,0,0)
	var l := Vector3.ZERO
	var r := Vector3.ZERO
	var lk := Vector3.ZERO
	var rk := Vector3.ZERO
	var head_r := Vector3(0,sin(t*1.3)*0.08,0)
	match pose:
		"walk":
			l.x = gait*0.54
			r.x = -gait*0.54
			a.x = -gait*0.35
			b.x = gait*0.35
			lk.x = maxf(0,-gait)*0.42
			rk.x = maxf(0,gait)*0.42
			body_y = absf(gait)*0.035
		"sit","tv":
			body_y = -0.40
			l.x = 1.36
			r.x = 1.36
			lk.x = -1.30
			rk.x = -1.30
			a.x = 0.55
			b.x = 0.55
			le.x = 0.7
			re.x = 0.7
		"talk":
			a.x = 0.45+sin(t*3)*0.18
			le.x = 0.9
			b.z = 0.22
			head_r.z = 0.07*sin(t*2)
		"hug":
			a = Vector3(1.10,0,-0.30)
			b = Vector3(1.10,0,0.30)
			le.x = 0.50
			re.x = 0.50
			head_r.z = 0.12
		"cook","clean","work":
			a.x = 0.65+sin(t*4.1)*0.22
			b.x = 0.65-sin(t*4.1)*0.22
			le.x = 0.7
			re.x = 0.7
			head_r.x = -0.17
		"sleep":
			body_y = 0.42
			root_rot.x = -PI/2
			a.z = -0.22
			b.z = 0.22
		"wave":
			b.x = 1.56
			b.z = 0.5
			re.x = 1.12+sin(t*6)*0.38
	if mood == "sad":
		head_r.x -= 0.16
		head_r.z = -0.09
	model.position.y = lerpf(model.position.y,body_y,blend)
	model.rotation = model.rotation.lerp(root_rot,blend)
	head_pivot.rotation = head_pivot.rotation.lerp(head_r,blend)
	left_arm.rotation = left_arm.rotation.lerp(a,blend)
	right_arm.rotation = right_arm.rotation.lerp(b,blend)
	left_elbow.rotation = left_elbow.rotation.lerp(le,blend)
	right_elbow.rotation = right_elbow.rotation.lerp(re,blend)
	left_leg.rotation = left_leg.rotation.lerp(l,blend)
	right_leg.rotation = right_leg.rotation.lerp(r,blend)
	left_knee.rotation = left_knee.rotation.lerp(lk,blend)
	right_knee.rotation = right_knee.rotation.lerp(rk,blend)
	var blink := 0.12 if fmod(t,4.1)<0.13 or pose=="sleep" else 1.0
	for eye in eye_parts:
		eye.scale.y = lerpf(eye.scale.y,blink,minf(delta*28,1.0))
