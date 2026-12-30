extends Node3D
## Procedural anime-style adult character. Kept lightweight for Android Compatibility renderer.
var feminine := false
var model: Node3D
var head_pivot: Node3D
var left_arm: Node3D
var right_arm: Node3D
var left_forearm: Node3D
var right_forearm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var left_knee: Node3D
var right_knee: Node3D
var eye_parts: Array[Node3D] = []
var brows: Array[MeshInstance3D] = []
var sleeves: Array[MeshInstance3D] = []
var lower_pants: Array[MeshInstance3D] = []
var skirt: MeshInstance3D
var top_material: StandardMaterial3D
var bottom_material: StandardMaterial3D
var skin: StandardMaterial3D
var hair: StandardMaterial3D
var hair_light: StandardMaterial3D
var shoe: StandardMaterial3D
var mouth: MeshInstance3D
var pose := "idle"
var mood := "happy"
var elapsed := 0.0
var phase := 0.0

func mat(hex: String, rough: float = 0.78) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(hex)
	m.roughness = rough
	m.metallic = 0.0
	m.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	momaterial(m)
	return m

func momaterial(m: StandardMaterial3D) -> void:
	m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL

func part(parent: Node3D, p: Vector3) -> Node3D:
	var n := Node3D.new()
	parent.add_child(n)
	n.position = p
	return n

func sphere(parent: Node3D, p: Vector3, size: Vector3, material: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 24
	mesh.rings = 12
	n.mesh = mesh
	n.position = p
	n.scale = size
	n.rotation = rot
	n.material_override = material
	parent.add_child(n)
	return n

func capsule(parent: Node3D, p: Vector3, radius: float, height: float, material: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = maxf(height, radius * 2.05)
	mesh.radial_segments = 16
	mesh.rings = 8
	n.mesh = mesh
	n.position = p
	n.rotation = rot
	n.material_override = material
	parent.add_child(n)
	return n

func box(parent: Node3D, p: Vector3, size: Vector3, material: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	n.mesh = mesh
	n.position = p
	n.rotation = rot
	n.material_override = material
	parent.add_child(n)
	return n

func cylinder(parent: Node3D, p: Vector3, top_radius: float, bottom_radius: float, height: float, material: Material) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height
	mesh.radial_segments = 24
	n.mesh = mesh
	n.position = p
	n.material_override = material
	parent.add_child(n)
	return n

func build(is_feminine: bool) -> void:
	feminine = is_feminine
	phase = 0.8 if feminine else 0.0
	model = part(self, Vector3.ZERO)
	skin = mat("#bd896b", 0.68)
	hair = mat("#26252d", 0.72)
	hair_light = mat("#46404b", 0.70)
	shoe = mat("#303846", 0.72)
	top_material = mat("#8db8ce", 0.78)
	bottom_material = mat("#43566b", 0.82)
	var shoulder := 0.40 if feminine else 0.44
	var hip := 0.33 if feminine else 0.35

	# Feet, articulated legs and a separate lower-leg joint.
	left_leg = part(model, Vector3(-hip * 0.34, 0.91, 0))
	right_leg = part(model, Vector3(hip * 0.34, 0.91, 0))
	for leg in [left_leg, right_leg]:
		capsule(leg, Vector3(0, -0.20, 0), 0.094, 0.45, bottom_material)
		var knee := part(leg, Vector3(0, -0.39, 0))
		capsule(knee, Vector3(0, -0.17, 0), 0.074, 0.39, bottom_material)
		lower_pants.append(knee.get_child(0) as MeshInstance3D)
		sphere(knee, Vector3(0, -0.35, -0.055), Vector3(0.17, 0.105, 0.29), shoe)
		if leg == left_leg:
			left_knee = knee
		else:
			right_knee = knee

	# Softly shaped waist and torso. Separate garment meshes allow outfit silhouettes.
	sphere(model, Vector3(0, 0.91, 0), Vector3(0.46, 0.29, 0.29), bottom_material)
	sphere(model, Vector3(0, 1.20, 0), Vector3(shoulder, 0.57, 0.32), top_material)
	sphere(model, Vector3(0, 1.00, -0.012), Vector3(0.34, 0.25, 0.30), top_material)
	skirt = cylinder(model,Vector3(0,0.90,0),0.18,0.27,0.32,bottom_material)
	skirt.visible = false
	capsule(model, Vector3(0, 1.52, 0), 0.075, 0.22, skin)
	var collar := mat("#f2e9df")
	sphere(model, Vector3(0, 1.43, -0.17), Vector3(0.17, 0.065, 0.045), collar)
	for y in [1.24, 1.12]:
		sphere(model, Vector3(0, y, -0.292), Vector3(0.018, 0.018, 0.012), mat("#d6c7b8"))

	# Shoulder pivots, sleeves, forearms and hands.
	left_arm = part(model, Vector3(-shoulder * 0.49, 1.39, 0))
	right_arm = part(model, Vector3(shoulder * 0.49, 1.39, 0))
	for arm in [left_arm, right_arm]:
		capsule(arm, Vector3(0, -0.15, 0), 0.075, 0.35, skin)
		sleeves.append(capsule(arm, Vector3(0, -0.10, 0), 0.091, 0.25, top_material))
		var forearm := part(arm, Vector3(0, -0.30, 0))
		capsule(forearm, Vector3(0, -0.14, 0), 0.061, 0.31, skin)
		sphere(forearm, Vector3(0, -0.31, -0.012), Vector3(0.095, 0.105, 0.075), skin)
		if arm == left_arm:
			left_forearm = forearm
		else:
			right_forearm = forearm

	# Head, ears, face and layered hair.
	head_pivot = part(model, Vector3(0, 1.63, 0))
	sphere(head_pivot, Vector3(0, 0.015, 0), Vector3(0.315, 0.405, 0.285), skin)
	for side in [-1.0, 1.0]:
		sphere(head_pivot, Vector3(side * 0.292, 0.015, 0.012), Vector3(0.060, 0.090, 0.060), skin)
		sphere(head_pivot, Vector3(side * 0.297, 0.015, -0.015), Vector3(0.025, 0.045, 0.024), mat("#a96f59"))
	# Hair cap and rear volume.
	sphere(head_pivot, Vector3(0, 0.145, 0.045), Vector3(0.345, 0.255, 0.315), hair)
	sphere(head_pivot, Vector3(0, -0.015, 0.178), Vector3(0.305, 0.355, 0.205), hair)
	for i in range(5):
		var x := -0.17 + float(i) * 0.085
		capsule(head_pivot, Vector3(x, 0.115 - absf(x) * 0.12, -0.225), 0.043, 0.235, hair_light if i % 2 == 0 else hair, Vector3(0, 0, -x * 1.8))
	if feminine:
		for side in [-1.0, 1.0]:
			capsule(head_pivot, Vector3(side * 0.245, -0.20, 0.045), 0.075, 0.63, hair, Vector3(0, 0, -side * 0.10))
			capsule(head_pivot, Vector3(side * 0.252, -0.26, -0.015), 0.027, 0.43, hair_light, Vector3(0, 0, -side * 0.10))
	else:
		for side in [-1.0, 1.0]:
			capsule(head_pivot, Vector3(side * 0.255, -0.035, 0.045), 0.055, 0.31, hair, Vector3(0, 0, -side * 0.08))

	# Large expressive anime eyes with layered iris, pupil and catchlights.
	for side in [-1.0, 1.0]:
		var eye := part(head_pivot, Vector3(side * 0.105, 0.025, -0.253))
		sphere(eye, Vector3.ZERO, Vector3(0.088, 0.082, 0.034), mat("#fff8f1", 0.35))
		sphere(eye, Vector3(0, -0.004, -0.025), Vector3(0.050, 0.059, 0.020), mat("#805d48", 0.34))
		sphere(eye, Vector3(0, -0.006, -0.041), Vector3(0.027, 0.039, 0.012), mat("#22232b", 0.3))
		sphere(eye, Vector3(-0.014, 0.018, -0.050), Vector3(0.014, 0.017, 0.008), mat("#ffffff", 0.2))
		sphere(eye, Vector3(0.014, -0.020, -0.049), Vector3(0.007, 0.008, 0.006), mat("#d8e7ed", 0.2))
		eye_parts.append(eye)
		var brow := box(head_pivot, Vector3(side * 0.108, 0.133, -0.257), Vector3(0.105, 0.018, 0.025), hair, Vector3(0, 0, -side * 0.08))
		brows.append(brow)
		box(head_pivot, Vector3(side * 0.108, -0.080, -0.246), Vector3(0.10, 0.012, 0.012), mat("#d99a87"))
	sphere(head_pivot, Vector3(0, -0.035, -0.278), Vector3(0.036, 0.043, 0.027), skin)
	mouth = sphere(head_pivot, Vector3(0, -0.125, -0.265), Vector3(0.075, 0.022, 0.018), mat("#9e5d5c"))
	sphere(head_pivot, Vector3(0, -0.140, -0.266), Vector3(0.047, 0.010, 0.010), mat("#e9aaa0"))
	set_outfit("Rumah")
	set_mood("happy")
	set_process(true)

func set_outfit(outfit: String) -> void:
	if top_material == null:
		return
	var palette := {
		"Rumah": ["#e4b4a0", "#687e94"] if feminine else ["#82b1cf", "#45566b"],
		"Piyama": ["#d8c4e2", "#a99bbb"] if feminine else ["#9bb5c7", "#788da2"],
		"Casual": ["#e7d8c7", "#5f8197"],
		"Kencan": ["#ba7888", "#394b61"] if feminine else ["#7e9bb3", "#344256"],
		"Kerja": ["#e9e4dc", "#3c4b5b"],
		"Pesta": ["#8d759e", "#474258"],
		"Formal": ["#e5ddcf", "#303e52"],
		"Couple": ["#83b5a6", "#526d78"],
		"Bepergian": ["#d7a96f", "#5c7188"],
		"Pantai": ["#76bdc5", "#d5ad7f"]
	}
	var colors: Array = palette.get(outfit, palette["Rumah"])
	top_material.albedo_color = Color(colors[0])
	bottom_material.albedo_color = Color(colors[1])
	var short_style := outfit in ["Rumah", "Casual", "Pantai"]
	for piece in lower_pants:
		piece.visible = not short_style
	for sleeve in sleeves:
		sleeve.visible = outfit not in ["Rumah", "Casual", "Pantai"]
	if is_instance_valid(skirt):
		skirt.visible = feminine and outfit in ["Kencan", "Pesta"]

func set_pose(new_pose: String) -> void:
	pose = new_pose

func set_mood(new_mood: String) -> void:
	mood = new_mood
	if is_instance_valid(mouth):
		mouth.scale.y = 0.030 if mood in ["happy", "shy"] else 0.018
	if brows.size() == 2:
		for i in range(2):
			brows[i].rotation.z = (0.08 if mood == "sad" else -0.04 if mood == "happy" else 0.0) * (-1.0 if i == 0 else 1.0)

func _process(delta: float) -> void:
	if model == null:
		return
	elapsed += delta
	var t := elapsed + phase
	var blend := minf(delta * 10.0, 1.0)
	var gait := sin(t * 6.0)
	var body_y := sin(t * 2.0) * 0.012
	var root_rot := Vector3.ZERO
	var left_arm_target := Vector3.ZERO
	var right_arm_target := Vector3.ZERO
	var left_forearm_target := Vector3.ZERO
	var right_forearm_target := Vector3.ZERO
	var left_leg_target := Vector3.ZERO
	var right_leg_target := Vector3.ZERO
	var left_knee_target := Vector3.ZERO
	var right_knee_target := Vector3.ZERO
	var head_target := Vector3(0, sin(t * 1.25) * 0.045, 0)
	match pose:
		"walk":
			left_leg_target.x = gait * 0.48
			right_leg_target.x = -gait * 0.48
			left_arm_target.x = -gait * 0.28
			right_arm_target.x = gait * 0.28
			left_knee_target.x = maxf(0, -gait) * 0.34
			right_knee_target.x = maxf(0, gait) * 0.34
			body_y = absf(gait) * 0.025
		"sit", "tv":
			body_y = -0.34
			left_leg_target.x = 1.25
			right_leg_target.x = 1.25
			left_knee_target.x = -1.18
			right_knee_target.x = -1.18
			left_arm_target.z = 0.30
			right_arm_target.z = -0.30
		"talk":
			right_arm_target.x = 0.35 + sin(t * 2.8) * 0.18
			right_arm_target.z = -0.30
			right_forearm_target.z = -0.18
			head_target.z = sin(t * 1.8) * 0.045
		"hug":
			left_arm_target.z = 1.18
			right_arm_target.z = -1.18
			left_forearm_target.z = 0.34
			right_forearm_target.z = -0.34
			head_target.z = 0.10
		"kiss":
			left_arm_target.z = 0.76
			right_arm_target.z = -0.76
			left_forearm_target.z = 0.22
			right_forearm_target.z = -0.22
			head_target.z = -0.12 if feminine else 0.12
		"sleep_portrait":
			left_arm_target.z = 0.46
			right_arm_target.z = -0.46
			head_target.z = 0.10
		"sleep":
			root_rot.x = -PI / 2.0
			left_arm_target.z = 0.20
			right_arm_target.z = -0.20
			head_target.z = 0.06
		"cuddle_sleep":
			root_rot.x = -PI / 2.0
			left_arm_target.z = 0.85
			right_arm_target.z = -0.30
			left_forearm_target.z = 0.30
			head_target.z = 0.08
		"cook", "clean", "work":
			left_arm_target.x = 0.62 + sin(t * 3.8) * 0.18
			right_arm_target.x = 0.62 - sin(t * 3.8) * 0.18
			left_forearm_target.x = -0.35
			right_forearm_target.x = -0.35
			head_target.x = -0.10
		"wave":
			right_arm_target.z = -1.65
			right_arm_target.x = -0.35
			right_forearm_target.z = -0.30
		"beach":
			left_arm_target.z = 0.12
			right_arm_target.z = -0.12
	model.position.y = lerpf(model.position.y, body_y, blend)
	model.rotation = model.rotation.lerp(root_rot, blend)
	head_pivot.rotation = head_pivot.rotation.lerp(head_target, blend)
	left_arm.rotation = left_arm.rotation.lerp(left_arm_target, blend)
	right_arm.rotation = right_arm.rotation.lerp(right_arm_target, blend)
	left_forearm.rotation = left_forearm.rotation.lerp(left_forearm_target, blend)
	right_forearm.rotation = right_forearm.rotation.lerp(right_forearm_target, blend)
	left_leg.rotation = left_leg.rotation.lerp(left_leg_target, blend)
	right_leg.rotation = right_leg.rotation.lerp(right_leg_target, blend)
	left_knee.rotation = left_knee.rotation.lerp(left_knee_target, blend)
	right_knee.rotation = right_knee.rotation.lerp(right_knee_target, blend)
	var blink := 0.12 if fmod(t, 4.0) < 0.13 else 1.0
	if pose in ["sleep", "sleep_portrait", "cuddle_sleep", "kiss"]:
		blink = 0.06
	for eye in eye_parts:
		eye.scale.y = lerpf(eye.scale.y, blink, minf(delta * 24.0, 1.0))
