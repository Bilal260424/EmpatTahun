extends CanvasLayer
class_name CharacterCreator

signal accepted(profile:Dictionary)
signal cancelled
var root:Control
var card:PanelContainer
var profile:Dictionary={"name":"Mahasiswa","gender":"male","skin":1,"hair":0,"hair_color":0,"shirt":0,"outfit":"tee","budget":"balanced"}
var field:LineEdit
var assignment:Label
var gender_opt:OptionButton
var face_opt:OptionButton
var skin_opt:OptionButton
var hair_opt:OptionButton
var hair_color_opt:OptionButton
var shirt_opt:OptionButton
var budget_opt:OptionButton
var budget_note:Label
var viewport:SubViewport
var actor:ActorVisual
var camera:Camera3D
var spin:float=0.0

func _ready() -> void:
	layer=10
	root=Control.new()
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var theme:=Theme.new()
	theme.default_font_size=19
	theme.default_font=preload("res://assets/fonts/BodySans.ttf")
	for type_name:String in ["Button","OptionButton","LineEdit"]:
		for state:String in ["normal","hover","pressed","focus"]:
			var style:=StyleBoxFlat.new()
			style.bg_color=Color("#405c55") if state=="normal" else Color("#597a6d")
			style.set_corner_radius_all(7)
			style.set_border_width_all(1)
			style.border_color=Color("#829080")
			for edge:int in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:style.set_content_margin(edge,8)
			theme.set_stylebox(state,type_name,style)
		theme.set_color("font_color",type_name,Color("#f3e9d4"))
	root.theme=theme
	var bg:=ColorRect.new()
	bg.color=Color("#192b2a")
	root.add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin:=MarginContainer.new()
	root.add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge: String in ["left","right","top","bottom"]:margin.add_theme_constant_override("margin_"+edge,32)
	var split:=HBoxContainer.new()
	split.add_theme_constant_override("separation",26)
	margin.add_child(split)
	card=PanelContainer.new()
	card.custom_minimum_size.x=485
	var panel_style:=StyleBoxFlat.new()
	panel_style.bg_color=Color("#263b37")
	panel_style.set_corner_radius_all(13)
	for s:int in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:panel_style.set_content_margin(s,22)
	card.add_theme_stylebox_override("panel",panel_style)
	split.add_child(card)
	var box:=VBoxContainer.new()
	box.add_theme_constant_override("separation",8)
	var scroll:=ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	card.add_child(scroll)
	box.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(box)
	box.add_child(label("Buat karakter",34,Color("#f3d29a")))
	box.add_child(label("KOS BONE  ·  MAHASISWA BARU",15,Color("#c8cbb5")))
	box.add_child(label("Nama panggilan",16))
	field=LineEdit.new()
	field.placeholder_text="Nama mahasiswa"
	field.max_length=24
	field.text=""
	field.custom_minimum_size.y=41
	box.add_child(field)
	gender_opt=select_row(box,"Karakter",["Laki-laki","Perempuan"],0)
	face_opt=select_row(box,"Bentuk wajah",["01 · Oval","02 · Ramping","03 · Lebar","04 · Kecil","05 · Tegas","06 · Bulat","07 · Ramping II","08 · Lebar II","09 · Oval II","10 · Natural","11 · Lebar III","12 · Ramping III","13 · Oval III","14 · Bulat II","15 · Oval IV","16 · Natural II","17 · Ramping IV","18 · Tegas II","19 · Oval V","20 · Lebar IV"],0)
	skin_opt=select_row(box,"Warna kulit",["Terang","Sawo matang","Cokelat","Gelap"],1)
	hair_opt=select_row(box,"Model rambut",["Pendek","Bergelombang","Panjang","Sanggul","Hijab","Topi"],0)
	hair_color_opt=select_row(box,"Warna rambut",["Hitam","Cokelat gelap","Cokelat"],0)
	shirt_opt=select_row(box,"Warna kaos",["Hijau gelap","Terracotta","Zaitun","Krem","Ungu tua"],0)
	budget_opt=select_row(box,"Anggaran",["Ketat · Rp180.000","Seimbang · Rp350.000","Longgar · Rp600.000"],1)
	budget_note=label("Anggaran mingguan fiktif; tidak memengaruhi kemampuan atau kepribadian.",16,Color("#e1caab"))
	budget_note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	box.add_child(budget_note)
	assignment=label("Kos Bone — Gedung Putra",18,Color("#e8c78c"))
	box.add_child(assignment)
	var note:=label("Penempatan gedung dan teman kos mengikuti pilihan karakter.",15,Color("#b9c7b7"))
	note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	box.add_child(note)
	var spacer:=Control.new()
	spacer.size_flags_vertical=Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	var start:=Button.new()
	start.text="Mulai perjalanan"
	start.custom_minimum_size.y=47
	start.pressed.connect(_accept)
	box.add_child(start)
	var back:=Button.new()
	back.text="Kembali"
	back.custom_minimum_size.y=38
	back.pressed.connect(func(): close();cancelled.emit())
	box.add_child(back)
	var right:=VBoxContainer.new()
	right.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	split.add_child(right)
	var container:=SubViewportContainer.new()
	container.stretch=true
	container.size_flags_vertical=Control.SIZE_EXPAND_FILL
	container.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	container.custom_minimum_size=Vector2(420,460)
	right.add_child(container)
	viewport=SubViewport.new()
	viewport.own_world_3d=true
	viewport.size=Vector2i(560,560)
	viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
	container.add_child(viewport)
	var preview_root:=Node3D.new()
	viewport.add_child(preview_root)
	var e:=Environment.new()
	e.background_mode=Environment.BG_COLOR
	e.background_color=Color("#344d4a")
	e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color=Color("#d6e0d1")
	e.ambient_light_energy=.62
	var w:=WorldEnvironment.new()
	w.environment=e
	preview_root.add_child(w)
	var sun:=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-38,155,0)
	sun.light_energy=1.3
	sun.light_color=Color("#ffe2b8")
	sun.shadow_enabled=true
	preview_root.add_child(sun)
	var fill:=DirectionalLight3D.new()
	fill.rotation_degrees=Vector3(-20,-35,0)
	fill.light_energy=.42
	fill.light_color=Color("#c1dce5")
	preview_root.add_child(fill)
	var ground:=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	plane.size=Vector2(8,8)
	ground.mesh=plane
	var gm:=StandardMaterial3D.new()
	gm.albedo_color=Color("#52665d")
	ground.material_override=gm
	preview_root.add_child(ground)
	actor=ActorVisual.new()
	preview_root.add_child(actor)
	camera=Camera3D.new()
	camera.position=Vector3(.25,1.10,-3.5)
	camera.fov=39
	preview_root.add_child(camera)
	camera.look_at(Vector3(0,.92,0))
	camera.current=true
	var turn:=HSlider.new()
	turn.min_value=-180
	turn.max_value=180
	turn.value=0
	turn.step=5
	turn.custom_minimum_size.y=28
	turn.value_changed.connect(func(v:float):actor.rotation.y=deg_to_rad(v))
	right.add_child(turn)
	var cap:=label("Geser untuk memutar model",14,Color("#c4d0c2"))
	cap.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	right.add_child(cap)
	gender_opt.item_selected.connect(func(index:int):
		# Distinct starting silhouette; the player can still change hair.
		hair_opt.select(2 if index==1 else 0)
		update_preview()
	)
	for o in [face_opt,skin_opt,hair_opt,hair_color_opt,shirt_opt,budget_opt]:
		o.item_selected.connect(func(_index:int): update_preview())
	root.hide()

func label(value:String,font_size:int,color:Color=Color("#eee8da")) -> Label:
	var l:=Label.new()
	l.text=value
	l.add_theme_font_size_override("font_size",font_size)
	l.add_theme_color_override("font_color",color)
	return l

func select_row(box:VBoxContainer,caption:String,values:Array,selected:int) -> OptionButton:
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",8)
	var l:=label(caption,16)
	l.custom_minimum_size.x=125
	row.add_child(l)
	var o:=OptionButton.new()
	o.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	o.custom_minimum_size.y=39
	for item in values:o.add_item(str(item))
	o.select(selected)
	row.add_child(o)
	box.add_child(row)
	return o

func open(existing:Dictionary={}) -> void:
	if not existing.is_empty():
		profile=existing.duplicate(true)
	field.text="" if str(profile.get("name","Mahasiswa"))=="Mahasiswa" else str(profile.get("name","Mahasiswa"))
	gender_opt.select(1 if str(profile.get("gender","male"))=="female" else 0)
	face_opt.select(clampi(int(profile.get("face",0)),0,19))
	skin_opt.select(clampi(int(profile.get("skin",1)),0,3))
	hair_opt.select(clampi(int(profile.get("hair",0)),0,5))
	hair_color_opt.select(clampi(int(profile.get("hair_color",0)),0,2))
	shirt_opt.select(clampi(int(profile.get("shirt",0)),0,4))
	budget_opt.select(maxi(0,["careful","balanced","flexible"].find(str(profile.get("budget","balanced")))))
	update_preview()
	root.show()
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS

func close() -> void:
	root.hide()
	viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED

func is_open() -> bool:
	return root.visible

func update_preview() -> void:
	profile["gender"]="female" if gender_opt.selected==1 else "male"
	profile["face"]=face_opt.selected
	profile["skin"]=skin_opt.selected
	profile["hair"]=hair_opt.selected
	profile["hair_color"]=hair_color_opt.selected
	profile["shirt"]=shirt_opt.selected
	profile["budget"]=["careful","balanced","flexible"][budget_opt.selected]
	profile["outfit"]="tee"
	assignment.text="Kos Bone — Gedung Putri" if profile["gender"]=="female" else "Kos Bone — Gedung Putra"
	actor.apply_profile(profile,true)

func _accept() -> void:
	update_preview()
	var value:String=field.text.strip_edges()
	profile["name"]=value if value!="" else "Mahasiswa"
	close()
	accepted.emit(profile.duplicate(true))
