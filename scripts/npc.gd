extends Node3D
class_name LocalNPC

var npc_id:String=""
var display_name:String=""
var role_name:String=""
var scheduled_states:Array=[]
var activity:String=""
var target:Vector3
var destination:Vector3
var visual:ActorVisual
var label:Label3D
var nameplate:Node3D
var walk_speed:float=1.6
var current_speed:float=0.0
var initialized:bool=false
var player_at:Vector3
var frozen:bool=false
var route:Array[Vector3]=[]
var idle_phase:float=0

func configure(id:String,name_text:String,role_text:String,shirt:Color,states:Array,gender:String="male",hair_style:int=0,skin:Color=Color("#bd8869"))->void:
	npc_id=id
	display_name=name_text
	role_name=role_text
	scheduled_states=states
	var variants:Dictionary={"chaca":1,"ratna":2,"alim":3,"nara":4,"dika":5,"reza":6,"nisa":7,"sela":8,"bimo":9}
	var variant:int=int(variants.get(id,0))
	var hair_colors:Array[Color]=[Color("#322b28"),Color("#4e3730"),Color("#25282b")]
	var pants_colors:Array[Color]=[Color("#444b51"),Color("#675b4d"),Color("#414f58")]
	visual=ActorVisual.new()
	visual.setup(shirt,pants_colors[variant%3],skin,hair_colors[variant%3],id=="nara",gender,hair_style,variant)
	add_child(visual)
	walk_speed=1.18+float(variant%4)*.14
	idle_phase=float(variant)*.65
	if id=="chaca":visual.scale=Vector3(1.08,.94,1.06)
	elif id=="ratna":visual.scale=Vector3(1.10,.90,1.10)
	elif id=="alim":visual.scale=Vector3(1.02,.97,1.04)
	elif id in ["reza","sela"]:visual.scale=Vector3(.96,1.04,.98)
	nameplate=Node3D.new()
	add_child(nameplate)
	nameplate.position.y=2.05
	var width:float=maxf(.66,float(display_name.length())*.055+.27)
	var plate:=MeshInstance3D.new()
	var mesh:=QuadMesh.new()
	mesh.size=Vector2(width,.25)
	plate.mesh=mesh
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color("#253c3a")
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode=BaseMaterial3D.BILLBOARD_DISABLED
	plate.material_override=mat
	plate.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	nameplate.add_child(plate)
	label=Label3D.new()
	label.text=display_name
	label.font=preload("res://assets/fonts/SignSans.ttf")
	label.font_size=32
	label.pixel_size=.004
	label.billboard=BaseMaterial3D.BILLBOARD_DISABLED
	label.position.z=.012
	label.modulate=Color("#fff1d6")
	label.outline_size=0
	label.render_priority=2
	label.no_depth_test=false
	nameplate.add_child(label)
	nameplate.visible=false

func update_schedule(minute:int,teleport:bool=false)->void:
	if scheduled_states.is_empty():return
	var selected:Dictionary=scheduled_states[0]
	for entry in scheduled_states:
		if minute>=int(entry["at"]):selected=entry
	var next:Vector3=selected["pos"]
	activity=str(selected["act"])
	if not initialized or teleport:
		position=next;target=next;destination=next;route.clear();current_speed=0
		initialized=true
	elif destination.distance_to(next)>.05:
		destination=next
		route.clear()
		# Residents use the hallway, then the doorway, rather than cutting walls.
		if next.x>30.0:
			var cx:float=46.0 if next.x<56.0 else 66.0
			if absf(position.x-cx)>1.2:
				route.append(Vector3(cx,0,position.z))
			if absf(next.x-cx)>1.2:
				route.append(Vector3(cx,0,next.z))
		route.append(next)
		target=route.pop_front()

func _process(delta:float)->void:
	if not initialized or not is_instance_valid(visual) or not is_visible_in_tree():return
	idle_phase+=delta
	var difference:=target-position
	difference.y=0.0
	if difference.length()<.12 and not route.is_empty():
		target=route.pop_front()
		difference=target-position
	var moving:bool=difference.length()>.09
	var want:float=walk_speed if moving and not frozen else 0.0
	var to_player:=player_at-position
	to_player.y=0.0
	if moving and to_player.length()<.85 and difference.normalized().dot(to_player.normalized())>.5:want=0.0
	current_speed=move_toward(current_speed,want,delta*3.5)
	if moving and not frozen:
		position=position.move_toward(target,current_speed*delta)
		visual.rotation.y=lerp_angle(visual.rotation.y,atan2(-difference.x,-difference.z),minf(delta*5.5,1.0))
	elif not moving and to_player.length()<2.1 and to_player.length()>.2:
		visual.rotation.y=lerp_angle(visual.rotation.y,atan2(-to_player.x,-to_player.z),minf(delta*2.2,1.0))
	visual.animate_walk(delta,current_speed)
	if not moving and visual.pivots.has("HeadPivot"):
		visual.pivots["HeadPivot"].rotation.y=sin(idle_phase*.7)*.08
