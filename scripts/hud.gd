extends CanvasLayer
class_name GameHUD

signal action(id: String)
var root: Control
var clock_label: Label
var weather_label:Label
var money_label: Label
var energy_bar: ProgressBar
var energy_label: Label
var food_bar: ProgressBar
var food_label: Label
var water_bar: ProgressBar
var water_label: Label
var dialog_scroll: ScrollContainer
var quest_label: Label
var prompt: Label
var toast_label: Label
var overlay: ColorRect
var dialog_panel: PanelContainer
var dialog_portrait: TextureRect
var dialog_title: Label
var dialog_text: Label
var dialog_buttons: VBoxContainer
var action_button: Button
var joystick_hint: PanelContainer
var help_label: Label
var toast_timeout: float = 0.0
const BODY:Font=preload("res://assets/fonts/BodySans.ttf")
const HEADING:Font=preload("res://assets/fonts/SignSans.ttf")
var mobile_mode: bool = false
var dialog_dismissible:bool=true
var action_touch_index:int=-1

func _ready() -> void:
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	var stats := _panel()
	_place(stats,0,0,0,0,18,14,306,221)
	var sb := VBoxContainer.new()
	sb.add_theme_constant_override("separation",5)
	stats.add_child(sb)
	clock_label = _label("Hari 1  |  08:00", 23, Color("#312c27"))
	clock_label.add_theme_font_override("font", HEADING)
	sb.add_child(clock_label)
	weather_label=_label("Cerah",17,Color("#776447"))
	sb.add_child(weather_label)
	money_label = _label("Rp350.000", 26, Color("#8c482d"))
	money_label.add_theme_font_override("font",HEADING)
	sb.add_child(money_label)
	var er := HBoxContainer.new()
	energy_label = _label("Energi 80",16,Color("#3b362d"))
	er.add_child(energy_label)
	energy_bar = ProgressBar.new()
	energy_bar.max_value = 100
	energy_bar.value = 80
	energy_bar.show_percentage = false
	energy_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	energy_bar.custom_minimum_size = Vector2(100,14)
	energy_bar.add_theme_stylebox_override("background",_style(Color("#e0d4be"),5))
	energy_bar.add_theme_stylebox_override("fill",_style(Color("#6b8d55"),5))
	er.add_child(energy_bar)
	sb.add_child(er)
	var food_row := _stat_row("Kenyang 75",Color("#d8a46b"))
	food_label=food_row.get_child(0);food_bar=food_row.get_child(1)
	sb.add_child(food_row)
	var water_row := _stat_row("Hidrasi 75",Color("#78bbcf"))
	water_label=water_row.get_child(0);water_bar=water_row.get_child(1)
	sb.add_child(water_row)

	var mission := _panel()
	_place(mission,0,0,0,0,18,236,364,330)
	var mb := VBoxContainer.new()
	mb.add_theme_constant_override("separation",4)
	mission.add_child(mb)
	mb.add_child(_label("MISI UTAMA",14,Color("#936239")))
	quest_label = _label("",19,Color("#3a342a"))
	quest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mb.add_child(quest_label)

	var top_right := HBoxContainer.new()
	top_right.add_theme_constant_override("separation",8)
	_place(top_right,1,0,1,0,-536,18,-18,73)
	for item in [["Agenda","agenda"],["Relasi","relations"],["Tas","bag"],["Menu","menu"]]:
		var b := _button(item[0])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func(): action.emit(item[1]))
		top_right.add_child(b)

	var prompt_panel := _panel()
	_place(prompt_panel,0.5,1,0.5,1,-285,-104,285,-42)
	prompt = _label("",21,Color("#392e24"))
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	prompt_panel.add_child(prompt)
	prompt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	action_button = _button("E  Interaksi")
	_place(action_button,1,1,1,1,-216,-104,-22,-35)
	action_button.pressed.connect(func(): action.emit("interact"))
	action_button.disabled = true

	help_label = _label("WASD / panah  •  tahan klik kanan: kamera  •  M: agenda",15,Color("#f2eadb"))
	var help_panel:=_panel(Color("#263b38"))
	_place(help_panel,0,1,0,1,16,-42,670,-8)
	help_panel.add_child(help_label)

	joystick_hint = _panel()
	_place(joystick_hint,0,1,0,1,24,-205,166,-65)
	var hint := _label("↑\n←  •  →\n↓\nGeser",24,Color("#6b4a35"))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	joystick_hint.add_child(hint)
	joystick_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE

	toast_label = _label("",19,Color("#fff1d1"))
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_place(toast_label,0.5,0,0.5,0,-380,20,380,62)
	toast_label.add_theme_color_override("font_shadow_color",Color("#253133"))
	toast_label.add_theme_constant_override("shadow_offset_x",2)
	toast_label.add_theme_constant_override("shadow_offset_y",2)

	overlay = ColorRect.new()
	overlay.color = Color(0.07,0.06,0.05,0.60)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(overlay)
	dialog_panel = _panel(Color("#233633"))
	dialog_panel.set_anchor(SIDE_LEFT,0.5)
	dialog_panel.set_anchor(SIDE_RIGHT,0.5)
	dialog_panel.set_anchor(SIDE_TOP,0.5)
	dialog_panel.set_anchor(SIDE_BOTTOM,0.5)
	dialog_panel.offset_left = -420
	dialog_panel.offset_right = 420
	dialog_panel.offset_top = -312
	dialog_panel.offset_bottom = 312
	overlay.add_child(dialog_panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation",16)
	dialog_panel.add_child(layout)
	dialog_title = _label("",34,Color("#f3d29a"))
	dialog_title.add_theme_font_override("font",HEADING)
	dialog_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var heading_row:=HBoxContainer.new()
	heading_row.add_theme_constant_override("separation",14)
	layout.add_child(heading_row)
	dialog_portrait=TextureRect.new()
	dialog_portrait.custom_minimum_size=Vector2(72,80)
	dialog_portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	dialog_portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	dialog_portrait.mouse_filter=Control.MOUSE_FILTER_IGNORE
	dialog_portrait.hide()
	heading_row.add_child(dialog_portrait)
	dialog_title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	dialog_title.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	heading_row.add_child(dialog_title)
	var sep := HSeparator.new()
	layout.add_child(sep)
	dialog_scroll=ScrollContainer.new()
	dialog_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	dialog_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	layout.add_child(dialog_scroll)
	var contents:=VBoxContainer.new()
	contents.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	contents.add_theme_constant_override("separation",16)
	dialog_scroll.add_child(contents)
	dialog_text = _label("",22,Color("#eee8da"))
	dialog_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog_text.size_flags_vertical = Control.SIZE_FILL
	contents.add_child(dialog_text)
	dialog_buttons = VBoxContainer.new()
	dialog_buttons.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	dialog_buttons.add_theme_constant_override("separation",9)
	contents.add_child(dialog_buttons)
	overlay.hide()
	set_mobile(OS.has_feature("mobile") or DisplayServer.is_touchscreen_available())

func _input(event:InputEvent)->void:
	if not mobile_mode:return
	if event is InputEventScreenTouch:
		if event.pressed:
			if action_button.get_global_rect().has_point(event.position):
				action_touch_index=event.index
				action.emit("interact")
				get_viewport().set_input_as_handled()
		elif event.index==action_touch_index:
			action_touch_index=-1
			get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	if toast_timeout > 0.0:
		toast_timeout -= delta
		if toast_timeout <= 0.0:
			toast_label.text = ""

func _stat_row(value:String,color:Color)->HBoxContainer:
	var row:=HBoxContainer.new()
	var l:=_label(value,16,Color("#3b362d"))
	l.custom_minimum_size.x=110
	row.add_child(l)
	var bar:=ProgressBar.new()
	bar.max_value=100
	bar.show_percentage=false
	bar.custom_minimum_size=Vector2(90,14)
	bar.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	bar.add_theme_stylebox_override("background",_style(Color("#e0d4be"),5))
	bar.add_theme_stylebox_override("fill",_style(color,5))
	row.add_child(bar)
	return row

func _style(color: Color, rounding: int = 10) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = rounding
	style.corner_radius_top_right = rounding
	style.corner_radius_bottom_left = rounding
	style.corner_radius_bottom_right = rounding
	for edge: int in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
		style.set_content_margin(edge,12)
	return style

func _panel(color: Color = Color(0.96,0.91,0.83,0.96)) -> PanelContainer:
	var p := PanelContainer.new()
	var sty := _style(color,14)
	sty.border_color = Color("#829080")
	sty.set_border_width_all(1)
	p.add_theme_stylebox_override("panel",sty)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p

func _label(value: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font",BODY)
	l.text = value
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _button(value: String) -> Button:
	var b := Button.new()
	b.text = value
	b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size.y = 52
	b.add_theme_font_override("font",HEADING)
	b.add_theme_font_size_override("font_size",19)
	b.add_theme_color_override("font_color",Color("#fff5df"))
	b.add_theme_color_override("font_disabled_color",Color("#9a9182"))
	b.add_theme_stylebox_override("normal",_style(Color("#405c55"),7))
	b.add_theme_stylebox_override("hover",_style(Color("#597a6d"),7))
	b.add_theme_stylebox_override("pressed",_style(Color("#2b443e"),7))
	b.add_theme_stylebox_override("disabled",_style(Color("#d8cbaf"),7))
	return b

func _place(c: Control,a_l:float,a_t:float,a_r:float,a_b:float,o_l:float,o_t:float,o_r:float,o_b:float) -> void:
	root.add_child(c)
	c.anchor_left = a_l
	c.anchor_top = a_t
	c.anchor_right = a_r
	c.anchor_bottom = a_b
	c.offset_left = o_l
	c.offset_top = o_t
	c.offset_right = o_r
	c.offset_bottom = o_b

func update_values(day: int, minute: int, cash: int, energy: int, food: int, water: int, quest: String) -> void:
	clock_label.text = "Hari %d  |  %02d:%02d" % [day, minute/60, minute%60]
	money_label.text = "Rp" + money_text(cash)
	energy_label.text = "Energi %d" % energy
	energy_bar.value = energy
	food_label.text = "Kenyang %d" % food
	food_bar.value = food
	water_label.text = "Hidrasi %d" % water
	water_bar.value = water
	quest_label.text = quest

func set_weather(value:String)->void:
	weather_label.text=value

func money_text(value: int) -> String:
	var digits := str(value)
	var out := ""
	for i in range(digits.length()):
		if i > 0 and (digits.length()-i)%3 == 0:
			out += "."
		out += digits[i]
	return out

func set_prompt(value: String) -> void:
	prompt.text = value if value != "" else "Dekati orang atau objek untuk berinteraksi"
	action_button.disabled = value == ""

func show_dialog(title_text: String, body_text: String, choices: Array, dismissible:bool=true) -> void:
	dialog_dismissible=dismissible
	var previous_scroll:int=dialog_scroll.scroll_vertical if overlay.visible and dialog_title.text==title_text else 0
	var portraits:Dictionary={"Ibu Chaca":"chaca","Nara":"nara","Reza":"reza","Nisa":"nisa","Dika":"dika","Sela":"sela","Dr. Maya":"maya","Pak Arga":"arga","Kak Fikri":"fikri","Bu Ratna":"ratna","Abah Toto":"alim","Mas Bimo":"bimo","Mbak Ayu":"ayu","Ibu Sopi":"andi","Kak Uni":"uni","Pak Tono":"tono","Pak Eko":"eko","Rina":"rina","Galih":"galih"}
	var portrait_id:String=str(portraits.get(title_text,""))
	dialog_portrait.visible=not portrait_id.is_empty()
	dialog_portrait.texture=load("res://assets/portraits/"+portrait_id+".svg") as Texture2D if not portrait_id.is_empty() else null
	dialog_title.text = title_text
	dialog_text.text = body_text
	for former in dialog_buttons.get_children():
		dialog_buttons.remove_child(former)
		former.queue_free()
	for choice in choices:
		var b := _button(str(choice["text"]))
		var identifier: String = str(choice["id"])
		b.disabled = bool(choice.get("disabled",false))
		b.pressed.connect(func(): action.emit(identifier))
		dialog_buttons.add_child(b)
	overlay.show()
	dialog_scroll.set_deferred("scroll_vertical",previous_scroll)

func hide_dialog() -> void:
	overlay.hide()

func is_open() -> bool:
	return overlay.visible

func show_toast(value: String) -> void:
	toast_label.text = value
	toast_timeout = 3.4

func set_mobile(value: bool) -> void:
	mobile_mode = value
	joystick_hint.visible = value
	help_label.text = "Geser kiri: gerak  •  geser kanan: kamera" if value else "WASD / panah  •  tahan klik kanan: kamera  •  M: agenda  •  T: kontrol HP"
