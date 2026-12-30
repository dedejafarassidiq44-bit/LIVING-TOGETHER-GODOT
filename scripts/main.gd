extends Node3D

const State = preload("res://scripts/game_state.gd")
const Apartment = preload("res://scripts/apartment.gd")
const Avatar = preload("res://scripts/avatar.gd")
const INK = Color("#eff5f8")
const MUTED = Color("#b0c6d6")
const ACCENT = Color("#79c5ef")
const BASE = Color("#122a42")
const MID = Color("#234b70")

var state = State.new()
var world: Node3D
var ui: Control
var layer: CanvasLayer
var mode := "title"
var selected_gender := "Cowok"
var panel: Control
var hud: Control
var footer: Control
var dialog: Control
var dialog_portrait_pose := "talk"
var dialog_portrait_mood := "happy"
var status_light: Label
var portrait_view: SubViewport
var portrait_model: Node3D
var portrait_slot: SubViewportContainer
var speaker_name: Label
var title_taps := 0
var dialog_queue: Array = []
var after_dialog: Callable
var last_activity := "Menikmati hari bersama"
var modal_open := false
var ambient_timer: float = 0.0
var save_exists := false
var setup_error: Label
var input_p: LineEdit
var input_q: LineEdit
var click_player: AudioStreamPlayer

func _ready() -> void:
	Engine.max_fps = 30
	world = Apartment.new()
	add_child(world)
	world.build()
	layer = CanvasLayer.new()
	add_child(layer)
	ui = Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ui)
	click_player = AudioStreamPlayer.new()
	add_child(click_player)
	# A short original interface tap; no background music or voice assets.
	var wave := AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate = 22050
	var bytes := PackedByteArray()
	bytes.resize(1764)
	for i in range(882):
		var value := int(sin(i*0.29)*exp(-i/105.0)*3200.0)
		bytes.encode_s16(i*2,value)
	wave.data = bytes
	click_player.stream = wave
	click_player.volume_db = -9
	save_exists = state.load_game()
	show_title()
	if "--self-test" in OS.get_cmdline_user_args():
		run_self_test()

func _process(delta: float) -> void:
	if mode == "title":
		ambient_timer += delta
		world.camera.position.x = 11.0 + sin(ambient_timer * 0.22) * 0.18
		world.camera.look_at(Vector3(0,0.8,0))
	elif mode == "game" and not modal_open:
		ambient_timer += delta
		if ambient_timer > 14.0:
			ambient_timer = 0.0
			world.idle_partner(state.hour)

func style(bg: Color, radius: int = 12, border_color: Color = Color.TRANSPARENT, border_width: int = 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.corner_radius_top_left = radius
	s.corner_radius_top_right = radius
	s.corner_radius_bottom_left = radius
	s.corner_radius_bottom_right = radius
	s.border_color = border_color
	s.set_border_width_all(border_width)
	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s

func set_rect(node: Control, rect: Rect2) -> void:
	node.position = rect.position
	node.size = rect.size

func surface(parent: Control, rect: Rect2, color: Color = Color("#142d46"), roundness: int = 14, border: bool = true) -> Panel:
	var p := Panel.new()
	p.mouse_filter = Control.MOUSE_FILTER_STOP
	parent.add_child(p)
	set_rect(p,rect)
	p.add_theme_stylebox_override("panel",style(color,roundness,Color("#52758e") if border else Color.TRANSPARENT,1 if border else 0))
	return p

func label(parent: Control, value: String, rect: Rect2, size_px: int = 24, color: Color = INK, wrap: bool = false, centered: bool = false) -> Label:
	var n := Label.new()
	parent.add_child(n)
	n.text = value
	n.add_theme_font_size_override("font_size",size_px)
	n.add_theme_color_override("font_color",color)
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if centered else HORIZONTAL_ALIGNMENT_LEFT
	n.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if wrap:
		n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	set_rect(n,rect)
	return n

func button(parent: Control, value: String, rect: Rect2, action: Callable, small: bool = false, secondary: bool = false) -> Button:
	var b := Button.new()
	parent.add_child(b)
	b.text = value
	b.add_theme_font_size_override("font_size",20 if small else 24)
	b.add_theme_color_override("font_color",INK)
	b.add_theme_color_override("font_pressed_color",Color("#d3edf9"))
	b.add_theme_color_override("font_hover_color",Color.WHITE)
	b.add_theme_color_override("font_disabled_color",Color("#7894a6"))
	b.add_theme_stylebox_override("normal",style(Color("#203e5a") if secondary else Color("#2d6696"),10,Color("#487493"),1))
	b.add_theme_stylebox_override("hover",style(Color("#427ead"),10,Color("#93cce7"),2))
	b.add_theme_stylebox_override("pressed",style(Color("#17466d"),10,ACCENT,2))
	b.add_theme_stylebox_override("disabled",style(Color("#23384b"),10,Color("#3d5a70"),1))
	b.add_theme_stylebox_override("focus",style(Color.TRANSPARENT,10,ACCENT,2))
	set_rect(b,rect)
	b.pressed.connect(func():
		click_player.play()
		action.call())
	return b

func field(parent: Control, placeholder: String, rect: Rect2, secret: bool = false) -> LineEdit:
	var edit := LineEdit.new()
	parent.add_child(edit)
	edit.placeholder_text = placeholder
	edit.max_length = 24 if not secret else 12
	edit.secret = secret
	edit.add_theme_font_size_override("font_size",24)
	edit.add_theme_color_override("font_color",INK)
	edit.add_theme_color_override("font_placeholder_color",MUTED)
	edit.add_theme_stylebox_override("normal",style(Color("#1a3953"),10,Color("#577d9a"),1))
	edit.add_theme_stylebox_override("focus",style(Color("#1a3953"),10,ACCENT,2))
	set_rect(edit,rect)
	return edit

func clear_ui() -> void:
	for n in ui.get_children():
		ui.remove_child(n)
		n.queue_free()
	panel = null
	hud = null
	footer = null
	dialog = null
	portrait_view = null
	portrait_slot = null
	portrait_model = null
	modal_open = false

func clear_dialog() -> void:
	if is_instance_valid(dialog):
		ui.remove_child(dialog)
		dialog.queue_free()
	dialog = null
	portrait_view = null
	portrait_slot = null
	portrait_model = null
	modal_open = false

func hide_world_actors() -> void:
	world.player.visible = true
	world.partner.visible = true

func show_title() -> void:
	clear_ui()
	mode = "title"
	world.set_beach_mode(false)
	world.camera.size = 13.1
	world.camera.h_offset = -2.7
	world.set_time(16)
	world.spawn_people(false,"Casual","Casual")
	world.player.position = Vector3(-0.45,0.05,1.24)
	world.partner.position = Vector3(0.09,0.05,1.24)
	world.player.set_pose("wave")
	world.partner.set_pose("talk")
	world.player.rotation.y = PI
	world.partner.rotation.y = PI
	var bg := surface(ui,Rect2(0,0,530,720),Color("#142d46"),0,false)
	label(bg,"",Rect2(47,30,420,32),21,ACCENT)
	var title_hit := Button.new()
	bg.add_child(title_hit)
	title_hit.flat = true
	title_hit.text = "LIVING\nTOGETHER"
	title_hit.alignment = HORIZONTAL_ALIGNMENT_LEFT
	title_hit.add_theme_font_size_override("font_size",65)
	title_hit.add_theme_color_override("font_color",ACCENT)
	title_hit.add_theme_color_override("font_hover_color",Color("#a9dfff"))
	title_hit.add_theme_color_override("font_pressed_color",ACCENT)
	set_rect(title_hit,Rect2(40,70,460,175))
	title_hit.pressed.connect(func():
		title_taps += 1
		if title_taps >= 10:
			title_taps=0
			show_developer_gate())
	label(bg,"Jalani hari, bangun hubungan,\ndan ciptakan rumah kalian.",Rect2(48,252,432,82),25,INK,true)
	button(bg,"Mulai permainan",Rect2(48,370,420,66),show_gender)
	var next := button(bg,"Lanjutkan",Rect2(48,450,420,62),continue_game,false,true)
	next.disabled = not save_exists
	button(bg,"Pengaturan",Rect2(48,526,420,58),show_settings,true,true)
	label(bg,"v0.1.0  •  Preview pengembangan",Rect2(48,653,440,35),18,MUTED)
	var tag := surface(ui,Rect2(936,28,316,51),Color(0.07,0.17,0.27,0.90),12,false)
	label(tag,"Apartemen kalian",Rect2(10,2,296,47),22,INK,false,true)

func show_gender() -> void:
	clear_ui()
	mode = "setup"
	var bg := surface(ui,Rect2(318,112,644,496),Color("#142d46"))
	label(bg,"Pilih sudut pandang",Rect2(30,26,584,54),36,INK,false,true)
	label(bg,"Siapa yang akan kamu mainkan?",Rect2(30,82,584,42),22,MUTED,false,true)
	button(bg,"Cowok",Rect2(38,166,274,150),func(): selected_gender="Cowok"; show_names())
	button(bg,"Cewek",Rect2(332,166,274,150),func(): selected_gender="Cewek"; show_names())
	label(bg,"Kedua karakter adalah orang dewasa.",Rect2(30,333,584,50),20,MUTED,true,true)
	button(bg,"Kembali",Rect2(38,408,568,62),show_title,true,true)

func show_names() -> void:
	clear_ui()
	mode = "setup"
	var bg := surface(ui,Rect2(300,70,680,580))
	label(bg,"Nama karakter",Rect2(40,24,600,56),36,INK,false,true)
	label(bg,"Pemain: %s  •  Pasangan: %s" % [selected_gender,"Cewek" if selected_gender=="Cowok" else "Cowok"],Rect2(40,80,600,44),22,MUTED,false,true)
	label(bg,"Nama pemain",Rect2(40,143,600,32),22)
	input_p=field(bg,"Masukkan nama pemain",Rect2(40,180,600,62))
	label(bg,"Nama pasangan",Rect2(40,267,600,32),22)
	input_q=field(bg,"Masukkan nama pasangan",Rect2(40,304,600,62))
	setup_error=label(bg,"",Rect2(40,374,600,47),19,Color("#f5a6a5"),true)
	button(bg,"Mulai cerita",Rect2(40,430,600,65),func():
		var p := input_p.text.strip_edges()
		var q := input_q.text.strip_edges()
		if p.is_empty() or q.is_empty():
			setup_error.text="Isi kedua nama sebelum memulai."
			return
		state.fresh(selected_gender,p,q)
		save_exists=true
		prepare_world()
		show_intro())
	button(bg,"Kembali",Rect2(40,510,600,48),show_gender,true,true)

func prepare_world() -> void:
	world.set_beach_mode(false)
	world.spawn_people(state.gender=="Cewek",state.player_outfit,state.partner_outfit)
	world.set_time(state.hour)
	world.set_child(state.child)
	world.camera.size=14.3
	world.camera.h_offset=-0.95

func continue_game() -> void:
	if not state.load_game():
		return
	prepare_world()
	if state.stage == "Pendekatan":
		show_approach()
	else:
		show_game()

func show_intro() -> void:
	clear_ui()
	mode = "approach"
	world.pose_pair("talk")
	var intro := [
		["Pemain","Hari itu aku bertemu %s. Aku ingin mengenalnya lebih dekat, tanpa terburu-buru." % state.partner_name],
		["Pasangan","Hai, %s. Senang akhirnya kita bisa ngobrol." % state.player_name],
		["Pemain","Mungkin ini awal dari sesuatu yang baik."]
	]
	show_exchange(intro,show_approach,"Awal pertemuan")

func show_approach() -> void:
	clear_ui()
	mode = "approach"
	if state.stage != "Pendekatan":
		show_game()
		return
	world.pose_pair("talk")
	var scenes := [
		{"title":"Pertemuan pertama","line":"Kamu biasa menghabiskan akhir pekan dengan apa?","choices":[["Mendengarkan dan bertanya balik",true],["Mengalihkan pembicaraan ke diri sendiri",false],["Pergi tanpa menjawab",false]]},
		{"title":"Saling mengenal","line":"Aku kadang butuh waktu sendiri. Kamu bisa menghargai itu?","choices":[["Tentu, kita bisa saling memberi ruang",true],["Aku ingin kamu selalu menemaniku",false],["Itu tidak penting",false]]},
		{"title":"Sebuah kencan","line":"Hari ini menyenangkan. Apa yang ingin kamu lakukan kedepannya?","choices":[["Membangun kepercayaan perlahan",true],["Memaksa hubungan segera serius",false],["Mengabaikan perasaannya",false]]},
		{"title":"Rencana bersama","line":"Bagaimana kalau kita mempertimbangkan hidup serumah?","choices":[["Bicarakan tanggung jawab dan persetujuan bersama",true],["Putuskan semuanya sendirian",false],["Menuntut tanpa mendengarkan",false]]}
	]
	var sc: Dictionary = scenes[mini(state.approach,3)]
	var banner := surface(ui,Rect2(24,22,398,98),Color("#142d46"))
	label(banner,"PENDEKATAN  %d / 4" % [state.approach+1],Rect2(15,10,367,32),21,ACCENT)
	label(banner,"Love  %d / %d" % [state.love,State.LOVE_HOME],Rect2(15,44,368,42),28)
	var opts: Array = []
	for pair in sc["choices"]:
		var good: bool = pair[1]
		opts.append([pair[0],func(): answer_approach(good)])
	show_choices(str(sc["title"]),str(sc["line"]),opts,"Pasangan",false)

func answer_approach(good: bool) -> void:
	if good:
		state.complete_approach()
		world.player.set_mood("happy")
		world.partner.set_mood("happy")
		if state.stage=="Serumah":
			show_exchange([["Pasangan","Aku senang kita mengambil keputusan bersama."],["Pemain","Selamat datang di rumah kita."]],func():
				prepare_world()
				show_game(),"Tinggal serumah")
		else:
			show_exchange([["Pasangan","Terima kasih sudah memahami aku."],["Pemain","Aku ingin terus mengenalmu."]],show_approach,"Hubungan membaik")
	else:
		state.love = maxi(0,state.love-8)
		world.partner.set_mood("sad")
		show_game_over("Pilihanmu menyakiti perasaan pasangan. Kamu bisa mencoba lagi dari checkpoint sebelum percakapan.")

func show_game_over(reason: String) -> void:
	clear_dialog()
	modal_open=true
	var overlay := surface(ui,Rect2(300,170,680,380),Color("#20364c"))
	dialog=overlay
	label(overlay,"Hubungan terhenti",Rect2(28,24,624,60),38,Color("#f3d0c9"),false,true)
	label(overlay,reason,Rect2(36,90,608,122),25,INK,true,true)
	button(overlay,"Ulang dari checkpoint",Rect2(36,230,608,68),func():
		state.retry()
		prepare_world()
		if state.stage=="Pendekatan":
			show_approach()
		else:
			show_game())
	button(overlay,"Menu utama",Rect2(36,309,608,49),show_title,true,true)

func show_game() -> void:
	clear_ui()
	world.set_beach_mode(false)
	mode = "game"
	ambient_timer=0
	world.camera.size=14.3
	world.camera.h_offset=-0.95
	world.set_time(state.hour)
	world.set_child(state.child)
	world.player.set_outfit(state.player_outfit)
	world.partner.set_outfit(state.partner_outfit)
	world.player.set_mood("normal")
	world.partner.set_mood("normal")
	build_hud()
	build_actions()
	build_footer()

func build_hud() -> void:
	hud=surface(ui,Rect2(20,18,1240,92),Color(0.07,0.17,0.27,0.96))
	label(hud,"%s & %s" % [state.player_name,state.partner_name],Rect2(18,10,315,36),26,INK)
	label(hud,state.stage+"  •  "+state.relationship_goal(),Rect2(18,46,380,34),16,MUTED,true)
	label(hud,"HARI / JAM",Rect2(420,10,140,25),16,MUTED)
	label(hud,"%d  ·  %02d:00" % [state.day,state.hour],Rect2(420,34,165,44),27)
	label(hud,"LOVE",Rect2(610,10,118,25),16,MUTED)
	label(hud,str(state.love),Rect2(610,34,120,44),29,Color("#ffb5ba"))
	label(hud,"UANG",Rect2(740,10,162,25),16,MUTED)
	label(hud,rupiah(state.money),Rect2(740,34,210,44),25,ACCENT)
	label(hud,"ENERGI • LAPAR",Rect2(980,10,240,25),16,MUTED)
	meter(hud,Rect2(980,43,108,20),state.energy,Color("#81c5b0"))
	meter(hud,Rect2(1102,43,108,20),state.hunger,Color("#efc38c"))

func meter(parent: Control, rect: Rect2, value: int, col: Color) -> void:
	var progress := ProgressBar.new()
	parent.add_child(progress)
	progress.show_percentage=false
	progress.max_value=100
	progress.value=value
	progress.add_theme_stylebox_override("background",style(Color("#2d4559"),5))
	progress.add_theme_stylebox_override("fill",style(col,5))
	set_rect(progress,rect)
	label(parent,str(value),Rect2(rect.position.x,rect.position.y+20,rect.size.x,18),13,MUTED,false,true)

func rupiah(amount: int) -> String:
	var s := str(amount)
	var out := ""
	for i in range(s.length()):
		if i>0 and (s.length()-i)%3==0:
			out+="."
		out+=s[i]
	return "Rp "+out

func build_actions() -> void:
	panel=surface(ui,Rect2(20,124,244,518),Color(0.07,0.17,0.27,0.96))
	label(panel,"Aktivitas",Rect2(14,9,216,46),28,ACCENT)
	var actions: Array
	if state.gender=="Cowok":
		actions=[["Ajak belanja","shopping"],["Kerja","work"],["Mengobrol","chat"],["Berpelukan","hug"],["Tidur","sleep"],["Kasih hadiah","gift"]]
	else:
		actions=[["Belanja","shopping"],["Beres-beres","clean"],["Mengobrol","chat"],["Menyenangkan","hug"],["Tidur","sleep"],["Kasih hadiah","gift"]]
	for i in range(actions.size()):
		var key: String=actions[i][1]
		button(panel,actions[i][0],Rect2(12,62+i*65,220,56),func(): activity(key),true)
	button(panel,"Aktivitas rumah",Rect2(12,455,220,48),func(): activity("home"),true,true)

func build_footer() -> void:
	footer=surface(ui,Rect2(20,654,1240,52),Color(0.07,0.17,0.27,0.96),10)
	button(footer,"Inventory",Rect2(7,5,150,42),show_inventory,true,true)
	button(footer,"Pakaian",Rect2(164,5,142,42),show_wardrobe,true,true)
	button(footer,"Hubungan",Rect2(313,5,155,42),show_relationship,true,true)
	button(footer,"Hari berikutnya",Rect2(475,5,185,42),func(): activity("sleep"),true,true)
	label(footer,last_activity,Rect2(673,4,390,44),18,MUTED,true)
	button(footer,"Menu",Rect2(1094,5,139,42),func(): state.save_game(); show_title(),true,true)

func refresh_game() -> void:
	show_game()

func open_modal(title: String, width: int = 420, height: int = 510) -> Panel:
	clear_dialog()
	modal_open=true
	var p := surface(ui,Rect2(1260-width,124,width,height),Color("#142d46"))
	dialog=p
	label(p,title,Rect2(18,10,width-80,48),30,ACCENT,true)
	button(p,"X",Rect2(width-49,13,36,36),close_modal,true,true)
	return p

func close_modal() -> void:
	clear_dialog()
	if mode=="game":
		refresh_game()
	elif mode=="title":
		show_title()
	elif mode=="approach":
		show_approach()

func portrait(parent: Control, is_player: bool, pose_name: String = "talk", rect: Rect2 = Rect2(18,64,384,184), mood_name: String = "happy") -> void:
	portrait_slot=SubViewportContainer.new()
	parent.add_child(portrait_slot)
	portrait_slot.stretch=true
	portrait_slot.mouse_filter=Control.MOUSE_FILTER_IGNORE
	set_rect(portrait_slot,rect)
	portrait_view=SubViewport.new()
	portrait_view.size=Vector2i(int(rect.size.x),int(rect.size.y))
	portrait_view.own_world_3d=true
	portrait_view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	portrait_slot.add_child(portrait_view)
	var env_node:=WorldEnvironment.new()
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("#31526c")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("#fff1e4")
	env.ambient_light_energy=0.90
	env_node.environment=env
	portrait_view.add_child(env_node)
	var light:=DirectionalLight3D.new()
	light.rotation_degrees=Vector3(-32,155,0)
	light.light_energy=1.0
	portrait_view.add_child(light)
	portrait_model=Avatar.new()
	portrait_view.add_child(portrait_model)
	var female: bool = state.gender=="Cewek" if is_player else state.gender!="Cewek"
	portrait_model.build(female)
	portrait_model.set_outfit(state.player_outfit if is_player else state.partner_outfit)
	portrait_model.set_pose(pose_name)
	portrait_model.set_mood(mood_name)
	var cam:=Camera3D.new()
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=1.55
	portrait_view.add_child(cam)
	cam.position=Vector3(0.04,1.40,-3.1)
	cam.look_at(Vector3(0,1.27,0))
	cam.current=true

func get_speaker(which: String) -> String:
	return state.player_name if which=="Pemain" else state.partner_name

func show_choices(title: String, description: String, options: Array, which: String = "", closable: bool = true, portrait_pose: String = "talk", portrait_mood: String = "happy") -> void:
	clear_dialog()
	modal_open=true
	var p := surface(ui,Rect2(838,124,422,518),Color("#142d46"))
	dialog=p
	label(p,title,Rect2(18,10,354,49),27,ACCENT,true)
	if closable:
		button(p,"X",Rect2(376,15,34,34),close_modal,true,true)
	var y := 68
	if not which.is_empty():
		portrait(p,which=="Pemain",portrait_pose,Rect2(16,66,390,140),portrait_mood)
		label(p,get_speaker(which),Rect2(18,210,386,31),22,ACCENT)
		y=243
	var description_height := 72 if not which.is_empty() else 106
	if not description.is_empty():
		label(p,description,Rect2(18,y,386,description_height),21,INK,true)
		y+=description_height+5
	var remaining := 505-y
	var per := mini(65,int(float(remaining)/maxi(options.size(),1)))
	for i in range(options.size()):
		var opt: Array=options[i]
		var b:=button(p,str(opt[0]),Rect2(15,y+i*per,392,per-6),opt[1],true)
		# Wrap long options to avoid overflowing on phone.
		b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		b.add_theme_font_size_override("font_size",18 if per<60 else 21)
		if opt.size()>2:
			b.disabled=not bool(opt[2])

func show_exchange(lines: Array, after: Callable, heading: String = "Percakapan", portrait_pose: String = "talk", portrait_mood: String = "happy") -> void:
	dialog_queue=lines.duplicate()
	after_dialog=after
	dialog_portrait_pose=portrait_pose
	dialog_portrait_mood=portrait_mood
	show_next_line(heading)

func show_next_line(heading: String) -> void:
	if dialog_queue.is_empty():
		clear_dialog()
		if after_dialog.is_valid():
			after_dialog.call()
		return
	var line: Array=dialog_queue.pop_front()
	clear_dialog()
	modal_open=true
	var p:=surface(ui,Rect2(838,124,422,518),Color("#142d46"))
	dialog=p
	label(p,heading,Rect2(18,10,386,49),27,ACCENT,true)
	portrait(p,line[0]=="Pemain",dialog_portrait_pose,Rect2(18,64,384,184),dialog_portrait_mood)
	label(p,get_speaker(str(line[0])),Rect2(18,255,386,37),25,ACCENT)
	label(p,str(line[1]),Rect2(18,299,386,124),24,INK,true)
	button(p,"Lanjut  ›",Rect2(18,440,386,59),func(): show_next_line(heading))

func complete_action(name: String, pose_name: String, delta: int, hours: int, lines: Array, income: int = 0, energy_delta: int = -5, hunger_delta: int = 4) -> void:
	clear_dialog()
	modal_open=true
	last_activity=name
	world.pose_pair(pose_name)
	state.apply(delta,hours,income,energy_delta,hunger_delta)
	world.set_time(state.hour)
	var portrait_pose := pose_name
	if pose_name in ["sleep","cuddle_sleep"]:
		portrait_pose = "sleep_portrait"
	var portrait_mood := "happy" if delta >= 0 else "sad"
	if pose_name in ["sleep","cuddle_sleep"]:
		portrait_mood = "peaceful"
	# The dialogue portrait mirrors the same action pose, not a generic talking pose.
	show_exchange(lines,func():
		if state.love==0 and state.stage!="Pendekatan":
			show_game_over("Hubungan perlu dipulihkan. Kembali ke checkpoint terakhir.")
		else:
			state.mark_checkpoint()
			state.save_game()
			refresh_game(),name,portrait_pose,portrait_mood)

func activity(key: String) -> void:
	match key:
		"shopping":
			show_choices("Belanja","Pilih kegiatan.",[
				["Belanja kebutuhan rumah",func(): show_shop()],
				["Jalan bersama pasangan",func(): complete_action("Jalan bersama","walk",6,2,[["Pemain","Mau jalan-jalan sebentar?"],["Pasangan","Ayo. Kita nikmati waktu berdua."]])],
				["Kencan ke pantai",beach_date],
				["Lihat inventory",show_inventory]])
		"work":
			show_choices("Kerja","Pilih durasi bekerja.",[
				["Kerja paruh waktu (+Rp 45.000)",func(): complete_action("Kerja paruh waktu","work",1,4,[["Pemain","Aku bekerja dulu, ya."],["Pasangan","Semangat! Jangan lupa istirahat."]],45000,-22,18)],
				["Kerja penuh (+Rp 90.000)",func(): complete_action("Kerja penuh","work",0,8,[["Pemain","Hari ini jadwalku penuh."],["Pasangan","Hati-hati. Aku tunggu di rumah."]],90000,-42,28)],
				["Istirahat bersama",func(): activity("sleep")]])
		"clean":
			show_choices("Beres-beres","Pilih bagian rumah.",[
				["Rapikan ruang tamu",func(): complete_action("Rapikan ruang tamu","clean",5,2,[["Pemain","Aku rapikan ruang tamu dulu."],["Pasangan","Aku bantu, ya."]],0,-12)],
				["Bersihkan dapur",func(): complete_action("Bersihkan dapur","cook",5,2,[["Pemain","Dapurnya sudah bersih."],["Pasangan","Terima kasih."]],0,-12)],
				["Rapikan kamar",func(): complete_action("Rapikan rumah","clean",4,1,[["Pasangan","Rumah terasa lebih nyaman."]],0,-8)]])
		"chat":
			show_choices("Mengobrol","Pilih topik percakapan.",[
				["Tentang hari ini",func(): complete_action("Mengobrol tentang hari ini","talk",6,1,[["Pemain","Gimana hari kamu?"],["Pasangan","Lumayan melelahkan, tapi aku senang bisa cerita sama kamu."],["Pemain","Aku dengerin."]])],
				["Tentang perasaan",func(): complete_action("Bicara dari hati","talk",8,1,[["Pemain","Apa ada sesuatu yang ingin kamu sampaikan?"],["Pasangan","Terima kasih sudah mau mendengarkan."]])],
				["Rencana masa depan",func(): complete_action("Rencana masa depan","talk",7,1,[["Pemain","Apa harapanmu untuk kita?"],["Pasangan","Kita jalani semuanya bersama, pelan-pelan."]])],
				["Mengabaikan pasangan",func(): complete_action("Hubungan merenggang","talk",-12,1,[["Pasangan","Aku merasa tidak didengarkan."]])]])
		"hug":
			show_choices("Waktu berdua","Pilih aktivitas yang disepakati bersama.",[
				["Berpelukan",func(): complete_action("Berpelukan","hug",8,1,[["Pemain","Boleh aku peluk?"],["Pasangan","Boleh. Aku juga ingin dekat denganmu."]])],
				["Ciuman",func(): complete_action("Momen romantis","kiss",7,1,[["Pemain","Boleh aku menciummu?"],["Pasangan","Iya, aku juga ingin."]])],
				["Tidur berpelukan",func(): sleep_action(true)],
				["Rencana keluarga",show_family,state.stage=="Menikah" and state.love>=State.LOVE_FAMILY]])
		"sleep":
			show_choices("Istirahat","Pilih cara beristirahat.",[
				["Tidur sampai pagi",func(): sleep_action(false)],
				["Tidur berpelukan",func(): sleep_action(true)],
				["Istirahat di sofa",func(): complete_action("Istirahat di sofa","sit",3,2,[["Pasangan","Istirahat sebentar, ya."]],0,25,5)]])
		"gift":
			var options: Array=[]
			for item in ["Bunga","Hadiah kecil"]:
				var gift: String=item
				options.append(["%s (x%d)" % [gift,state.count(gift)],func(): give_gift(gift),state.count(gift)>0])
			options.append(["Beli hadiah",show_shop])
			show_choices("Kasih hadiah","Pilih barang dari inventory.",options)
		"home":
			show_choices("Aktivitas rumah","Habiskan waktu di apartemen.",[
				["Memasak bersama",cook_action],
				["Menonton TV",func(): complete_action("Nonton TV bersama","tv",4,2,[["Pemain","Mau nonton apa hari ini?"],["Pasangan","Apa saja, asal bareng kamu."]],0,8,9)],
				["Beres-beres",func(): activity("clean")],
				["Kerja",func(): activity("work")]])

func cook_action() -> void:
	var item := "Sayuran" if state.count("Sayuran")>0 else "Bahan sarapan"
	if not state.consume(item):
		show_choices("Memasak","Bahan makanan habis. Beli dulu di toko.",[["Buka toko",show_shop],["Kembali",func(): activity("home")]])
		return
	complete_action("Memasak bersama","cook",6,2,[["Pemain","Aku siapkan makanannya."],["Pasangan","Enak! Terima kasih sudah memasak."]],0,-7,-42)

func give_gift(item: String) -> void:
	if not state.consume(item):
		return
	complete_action("Memberi hadiah","talk",10,1,[["Pemain","Aku punya sesuatu buat kamu."],["Pasangan","Wah, terima kasih sudah mengingatku!"]])

func sleep_action(cuddle: bool) -> void:
	world.pose_pair("cuddle_sleep" if cuddle else "sleep")
	if cuddle:
		state.apply(5,0,0,0,0)
	state.rest()
	last_activity="Tidur berpelukan" if cuddle else "Hari baru"
	show_exchange([["Pemain","Selamat malam."],["Pasangan","Selamat tidur. Aku nyaman di dekatmu."]],func():
		world.set_time(state.hour)
		world.set_child(state.child)
		world.pose_pair("idle")
		refresh_game(),"Istirahat","sleep_portrait","peaceful")

func beach_date() -> void:
	var old_player_outfit: String = state.player_outfit
	var old_partner_outfit: String = state.partner_outfit
	state.player_outfit = "Pantai"
	state.partner_outfit = "Pantai"
	world.set_beach_mode(true)
	world.player.set_outfit("Pantai")
	world.partner.set_outfit("Pantai")
	world.pose_pair("beach")
	state.apply(9,3,0,-10,8)
	show_exchange([["Pemain","Anginnya enak. Senang bisa jalan ke pantai bareng kamu."],["Pasangan","Aku suka suasana seperti ini. Kita foto bareng, yuk."],["Pemain","Tentu. Hari ini jadi kenangan yang bagus."]],func():
		world.set_beach_mode(false)
		state.player_outfit = old_player_outfit
		state.partner_outfit = old_partner_outfit
		prepare_world()
		state.mark_checkpoint()
		state.save_game()
		refresh_game(),"Kencan di pantai","talk","happy")

func show_shop() -> void:
	var p:=open_modal("Toko")
	label(p,rupiah(state.money),Rect2(18,62,386,36),23,ACCENT)
	var i:=0
	for item in State.ITEMS.keys():
		var item_name: String=item
		var cost: int=State.ITEMS[item_name]
		var b:=button(p,"%s · %s" % [item_name,rupiah(cost)],Rect2(15,106+59*i,390,51),func():
			if state.buy(item_name):
				last_activity="Membeli "+item_name
			show_shop(),true)
		b.add_theme_font_size_override("font_size",18)
		b.disabled=state.money<cost
		i+=1
	button(p,"Selesai",Rect2(15,466,390,38),refresh_game,true,true)

func show_inventory() -> void:
	var p:=open_modal("Inventory")
	label(p,"Barang yang sudah dibeli",Rect2(18,62,386,38),20,MUTED)
	var i:=0
	for item in State.ITEMS.keys():
		var count_value: int=state.count(item)
		var row:=surface(p,Rect2(15,108+i*52,390,44),Color("#1d3c56"),7,false)
		label(row,str(item),Rect2(10,0,290,44),20)
		label(row,"× "+str(count_value),Rect2(302,0,75,44),22,ACCENT,false,true)
		i+=1
	button(p,"Pergi ke toko",Rect2(15,435,390,66),show_shop,true)

func show_wardrobe() -> void:
	var p:=open_modal("Pakaian")
	label(p,"Pilih karakter.",Rect2(18,72,386,52),23,MUTED)
	button(p,"Pemain · "+state.player_name,Rect2(15,138,390,73),func(): wardrobe_for(true),true)
	button(p,"Pasangan · "+state.partner_name,Rect2(15,226,390,73),func(): wardrobe_for(false),true)
	label(p,"Setiap pilihan mengubah palet, lapisan lengan, dan bentuk pakaian karakter.",Rect2(18,322,386,150),18,MUTED,true)

func wardrobe_for(is_player: bool) -> void:
	var p:=open_modal("Pakaian · "+(state.player_name if is_player else state.partner_name))
	var chosen: String=state.player_outfit if is_player else state.partner_outfit
	label(p,"Saat ini: "+chosen,Rect2(18,62,386,35),22,ACCENT)
	for i in range(State.OUTFITS.size()):
		var outfit: String=State.OUTFITS[i]
		var b:=button(p,outfit,Rect2(15+(i%2)*198,108+int(i/2)*68,190,58),func():
			if is_player:
				state.player_outfit=outfit
			else:
				state.partner_outfit=outfit
			state.save_game()
			world.player.set_outfit(state.player_outfit)
			world.partner.set_outfit(state.partner_outfit)
			wardrobe_for(is_player),true,outfit!=chosen)
		# Outfit Pantai can be previewed in the wardrobe and worn during a beach date.
		b.disabled=false

func show_relationship() -> void:
	var p:=open_modal("Hubungan")
	label(p,state.stage,Rect2(18,68,386,51),33)
	label(p,"Love: %d" % state.love,Rect2(18,125,386,60),39,Color("#ffb5ba"))
	label(p,state.relationship_goal(),Rect2(18,188,386,68),21,MUTED,true)
	label(p,"Serumah 40  •  Menikah 150  •  Keluarga 250",Rect2(18,261,386,70),18,MUTED,true)
	var marriage:=button(p,"Bicarakan pernikahan",Rect2(15,345,390,65),func():
		show_exchange([["Pemain","Kamu siap membicarakan pernikahan?"],["Pasangan","Iya, aku siap melangkah bersama."]],func():
			if state.marry():
				last_activity="Kalian telah menikah"
			refresh_game(),"Pernikahan"),true)
	marriage.disabled=state.stage!="Serumah" or state.love<State.LOVE_MARRIAGE
	var family:=button(p,"Rencana keluarga",Rect2(15,428,390,65),show_family,true)
	family.disabled=state.stage!="Menikah" or state.love<State.LOVE_FAMILY or state.child or state.expecting>0

func show_family() -> void:
	show_choices("Rencana keluarga","Kalian berdua perlu menyepakati keputusan ini.",[
		["Mulai merencanakan keluarga",func(): fade_family(false),state.stage=="Menikah" and state.love>=State.LOVE_FAMILY and not state.child and state.expecting==0],
		["Tunda dengan kontrasepsi (x%d)" % state.count("Kondom Sutra"),func(): fade_family(true),state.count("Kondom Sutra")>0],
		["Belum siap",func(): complete_action("Saling menghargai","talk",2,1,[["Pasangan","Tidak perlu buru-buru. Kita bicarakan lagi nanti."]])]])

func fade_family(protected: bool) -> void:
	clear_dialog()
	var message: String=state.plan_family(protected)
	modal_open=true
	var black:=surface(ui,Rect2(0,0,1280,720),Color.BLACK,0,false)
	dialog=black
	label(black,"Waktu berlalu…",Rect2(100,290,1080,80),28,Color("#d9e3e9"),false,true)
	button(black,"Lanjut",Rect2(450,410,380,65),func():
		show_exchange([["Pasangan",message]],refresh_game,"Rencana keluarga"),true,true)

func show_settings() -> void:
	clear_dialog()
	modal_open=true
	var p:=surface(ui,Rect2(535,190,675,330))
	dialog=p
	label(p,"Pengaturan",Rect2(24,14,627,60),34,ACCENT)
	label(p,"Suara tombol",Rect2(24,86,300,44),25)
	var sound:=button(p,"Aktif" if click_player.volume_db>-70 else "Nonaktif",Rect2(350,80,288,58),func():
		click_player.volume_db=-80 if click_player.volume_db>-70 else -9
		show_settings(),true)
	label(p,"Musik dan suara adegan belum ditambahkan.",Rect2(24,158,627,70),22,MUTED,true)
	button(p,"Kembali",Rect2(24,244,627,64),show_title,true,true)

func show_developer_gate() -> void:
	clear_dialog()
	modal_open=true
	var p:=surface(ui,Rect2(530,170,665,380))
	dialog=p
	label(p,"Developer Studio",Rect2(22,16,620,54),33,ACCENT)
	var attempts_left: int=maxi(0,5-state.pin_attempts)
	label(p,"Masukkan PIN · %d percobaan tersisa" % attempts_left,Rect2(22,80,620,45),21,MUTED)
	var pin:=field(p,"PIN",Rect2(22,136,620,64),true)
	var go:=button(p,"Masuk",Rect2(22,218,620,60),func():
		if pin.text.sha256_text()==state.developer_pin_hash:
			state.pin_attempts=0
			state.save_game()
			show_developer_studio()
		else:
			state.pin_attempts+=1
			state.save_game()
			show_developer_gate())
	go.disabled=attempts_left<=0
	button(p,"Kembali",Rect2(22,292,620,59),show_title,true,true)

func show_developer_studio() -> void:
	clear_dialog()
	modal_open=true
	var p:=surface(ui,Rect2(500,135,730,450))
	dialog=p
	label(p,"Developer Studio",Rect2(22,16,680,54),34,ACCENT)
	label(p,"Alat pengembangan lokal · bukan keamanan akun\nVersi 0.1.0 • Target Android landscape / 30 FPS",Rect2(22,79,680,84),22,MUTED,true)
	var pin:=field(p,"PIN baru (6 digit)",Rect2(22,181,680,65),true)
	var message:=label(p,"",Rect2(22,256,680,55),20,ACCENT,true)
	button(p,"Ubah PIN",Rect2(22,315,330,62),func():
		if pin.text.length()!=6 or not pin.text.is_valid_int() or pin.text.begins_with("-") or pin.text.begins_with("+"):
			message.text="PIN harus 6 angka."
			return
		state.developer_pin_hash=pin.text.sha256_text()
		state.pin_attempts=0
		state.save_game()
		message.text="PIN lokal diperbarui.",true)
	button(p,"Kembali",Rect2(370,315,332,62),show_title,true,true)

func run_self_test() -> void:
	# Exercise the actual game routes, user-data isolated by CI.
	state.fresh("Cowok","Raka","Mira")
	prepare_world()
	show_intro()
	await get_tree().process_frame
	show_approach()
	assert(state.love==0)
	answer_approach(true)
	await get_tree().process_frame
	for i in range(3):
		state.complete_approach()
	assert(state.stage=="Serumah" and state.love==40)
	show_game()
	activity("chat")
	await get_tree().process_frame
	show_shop()
	assert(state.buy("Bunga"))
	assert(state.count("Bunga")==1)
	show_inventory()
	assert(state.consume("Bunga"))
	state.apply(110,2)
	assert(state.marry())
	state.apply(100,2)
	assert(state.buy("Kondom Sutra"))
	show_relationship()
	assert(state.plan_family(true).contains("menunda"))
	assert(state.count("Kondom Sutra")==0)
	assert(state.plan_family(false).contains("memulai"))
	state.apply(0,168)
	assert(state.child)
	state.save_game()
	var copy=State.new()
	assert(copy.load_game() and copy.child and copy.gender=="Cowok")
	state.fresh("Cewek","Mira","Raka")
	prepare_world()
	for i in range(4):
		state.complete_approach()
	show_game()
	activity("clean")
	await get_tree().process_frame
	show_wardrobe()
	wardrobe_for(false)
	await get_tree().process_frame
	world.set_beach_mode(true)
	assert(world.beach_root.visible)
	world.pose_pair("kiss")
	world.pose_pair("cuddle_sleep")
	world.set_beach_mode(false)
	assert(not world.beach_root.visible)
	print("LIVING TOGETHER self-test passed: dual POV, checkpoints, scenes, shopping, relationship, save, wardrobe, kiss/cuddle poses, beach location.")
	get_tree().quit()
