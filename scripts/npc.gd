extends Node3D
class_name LocalNPC

var npc_id: String = ""
var display_name: String = ""
var role_name: String = ""
var scheduled_states: Array = []
var activity: String = ""
var target: Vector3
var visual: ActorVisual
var label: Label3D
var walk_speed: float = 1.6
var initialized: bool = false

func configure(id: String, name_text: String, role_text: String, shirt: Color, states: Array, gender:String="male", hair_style:int=0, skin:Color=Color("#bd8869")) -> void:
	npc_id = id
	display_name = name_text
	role_name = role_text
	scheduled_states = states
	visual = ActorVisual.new()
	visual.setup(shirt, Color("#444b51"), skin, Color("#322b28"), id == "nara",gender,hair_style)
	add_child(visual)
	if id=="chaca":visual.scale=Vector3(1.08,.94,1.06)
	elif id=="ratna":visual.scale=Vector3(1.10,.90,1.10)
	elif id=="alim":visual.scale=Vector3(1.02,.97,1.04)
	elif id in ["reza","sela"]:visual.scale=Vector3(.96,1.04,.98)
	label = Label3D.new()
	label.text = display_name
	label.font_size = 40
	label.pixel_size = 0.008
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color("#f9f2dc")
	label.outline_size = 9
	label.position.y = 2.3
	add_child(label)

func update_schedule(minute: int, teleport: bool = false) -> void:
	if scheduled_states.is_empty():
		return
	var schedule: Dictionary = scheduled_states[0]
	for entry in scheduled_states:
		if minute >= int(entry["at"]):
			schedule = entry
	target = schedule["pos"]
	activity = schedule["act"]
	label.text = display_name + "\n" + activity
	if not initialized or teleport or position.distance_to(target)>25.0:
		position = target
		initialized = true

func _process(delta: float) -> void:
	if not initialized or not is_instance_valid(visual):
		return
	var difference := target - position
	difference.y = 0.0
	var moving := difference.length() > 0.07
	if moving:
		position = position.move_toward(target, walk_speed * delta)
		visual.rotation.y = lerp_angle(visual.rotation.y, atan2(-difference.x, -difference.z), minf(delta * 7.0, 1.0))
	visual.animate_walk(delta, walk_speed if moving else 0.0)
