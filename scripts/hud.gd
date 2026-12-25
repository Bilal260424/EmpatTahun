extends CanvasLayer
class_name GameHUD

signal action(id: String)
var root: Control
var clock_label: Label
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
var dialog_title: Label
var dialog_text: Label
var dialog_buttons: VBoxContainer
var action_button: Button
var joystick_hint: PanelContainer
var help_label: Label
var toast_timeout: float = 0.0
var mobile_mode: bool = false

func _ready() -> void:
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	var stats := _panel()
	_place(stats,0,0,0,0,18,14,306,192)
	var sb := VBoxContainer.new()
	sb.add_theme_constant_override("separation",5)
	stats.add_child(sb)
	clock_label = _label("Hari 1  |  08:00", 22, Color("#f7e8cc"))
	sb.add_child(clock_label)
	money_label = _label("Rp350.000", 24, Color("#e6c987"))
	sb.add_child(money_label)
	var er := HBoxContainer.new()
	energy_label = _label("Energi 80",16,Color("#f0e7d6"))
	er.add_child(energy_label)
	energy_bar = ProgressBar.new()
	energy_bar.max_value = 100
	energy_bar.value = 80
	energy_bar.show_percentage = false
	energy_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	energy_bar.custom_minimum_size = Vector2(100,14)
	energy_bar.add_theme_stylebox_override("background",_style(Color("#35474a"),5))
	energy_bar.add_theme_stylebox_override("fill",_style(Color("#8fb48b"),5))
	er.add_child(energy_bar)
	sb.add_child(er)
	var food_row := _stat_row("Kenyang 75",Color("#d8a46b"))
	food_label=food_row.get_child(0);food_bar=food_row.get_child(1)
	sb.add_child(food_row)
	var water_row := _stat_row("Hidrasi 75",Color("#78bbcf"))
	water_label=water_row.get_child(0);water_bar=water_row.get_child(1)
	sb.add_child(water_row)

	var mission := _panel()
	_place(mission,0,0,0,0,18,205,350,290)
	var mb := VBoxContainer.new()
	mb.add_theme_constant_override("separation",4)
	mission.add_child(mb)
	mb.add_child(_label("MISI UTAMA",14,Color("#d2b987")))
	quest_label = _label("",19,Color("#f6f1e6"))
	quest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mb.add_child(quest_label)

	var top_right := HBoxContainer.new()
	top_right.add_theme_constant_override("separation",8)
	_place(top_right,1,0,1,0,-420,18,-18,68)
	for item in [["Agenda","agenda"],["Tas","bag"],["Menu","menu"]]:
		var b := _button(item[0])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func(): action.emit(item[1]))
		top_right.add_child(b)

	var prompt_panel := _panel()
	_place(prompt_panel,0.5,1,0.5,1,-285,-104,285,-42)
	prompt = _label("",21,Color("#f6ead1"))
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	prompt_panel.add_child(prompt)
	prompt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	action_button = _button("E  Interaksi")
	_place(action_button,1,1,1,1,-216,-104,-22,-35)
	action_button.pressed.connect(func(): action.emit("interact"))
	action_button.disabled = true

	help_label = _label("WASD / panah  •  tahan klik kanan: kamera  •  M: agenda",15,Color("#e8e0ce"))
	_place(help_label,0,1,0,1,22,-32,650,-9)

	joystick_hint = _panel()
	_place(joystick_hint,0,1,0,1,24,-205,166,-65)
	var hint := _label("↑\n←  •  →\n↓\nGeser",24,Color("#eeeece"))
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
	overlay.color = Color(0.04,0.09,0.10,0.55)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(overlay)
	dialog_panel = _panel(Color("#263b3d"))
	dialog_panel.set_anchor(SIDE_LEFT,0.5)
	dialog_panel.set_anchor(SIDE_RIGHT,0.5)
	dialog_panel.set_anchor(SIDE_TOP,0.5)
	dialog_panel.set_anchor(SIDE_BOTTOM,0.5)
	dialog_panel.offset_left = -325
	dialog_panel.offset_right = 325
	dialog_panel.offset_top = -305
	dialog_panel.offset_bottom = 305
	overlay.add_child(dialog_panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation",12)
	dialog_panel.add_child(layout)
	dialog_title = _label("",29,Color("#f1ddae"))
	dialog_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(dialog_title)
	var sep := HSeparator.new()
	layout.add_child(sep)
	dialog_text = _label("",20,Color("#f0ede1"))
	dialog_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog_text.size_flags_vertical = Control.SIZE_FILL
	layout.add_child(dialog_text)
	dialog_scroll=ScrollContainer.new()
	dialog_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	dialog_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	layout.add_child(dialog_scroll)
	dialog_buttons = VBoxContainer.new()
	dialog_buttons.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	dialog_buttons.add_theme_constant_override("separation",7)
	dialog_scroll.add_child(dialog_buttons)
	overlay.hide()
	set_mobile(OS.has_feature("mobile") or DisplayServer.is_touchscreen_available())

func _process(delta: float) -> void:
	if toast_timeout > 0.0:
		toast_timeout -= delta
		if toast_timeout <= 0.0:
			toast_label.text = ""

func _stat_row(value:String,color:Color)->HBoxContainer:
	var row:=HBoxContainer.new()
	var l:=_label(value,16,Color("#f0e7d6"))
	l.custom_minimum_size.x=110
	row.add_child(l)
	var bar:=ProgressBar.new()
	bar.max_value=100
	bar.show_percentage=false
	bar.custom_minimum_size=Vector2(90,14)
	bar.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	bar.add_theme_stylebox_override("background",_style(Color("#35474a"),5))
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

func _panel(color: Color = Color(0.10,0.17,0.18,0.91)) -> PanelContainer:
	var p := PanelContainer.new()
	var sty := _style(color,10)
	sty.border_color = Color(0.71,0.76,0.65,0.28)
	sty.set_border_width_all(1)
	p.add_theme_stylebox_override("panel",sty)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p

func _label(value: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = value
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _button(value: String) -> Button:
	var b := Button.new()
	b.text = value
	b.custom_minimum_size.y = 46
	b.add_theme_font_size_override("font_size",18)
	b.add_theme_color_override("font_color",Color("#f1e9d6"))
	b.add_theme_color_override("font_disabled_color",Color("#879491"))
	b.add_theme_stylebox_override("normal",_style(Color("#345b57"),7))
	b.add_theme_stylebox_override("hover",_style(Color("#48766e"),7))
	b.add_theme_stylebox_override("pressed",_style(Color("#263f3c"),7))
	b.add_theme_stylebox_override("disabled",_style(Color("#354347"),7))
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

func show_dialog(title_text: String, body_text: String, choices: Array) -> void:
	var previous_scroll:int=dialog_scroll.scroll_vertical if overlay.visible and dialog_title.text==title_text else 0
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
