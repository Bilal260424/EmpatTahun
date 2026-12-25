extends Node3D
class_name ActorVisual

var model: Node3D
var pivots: Dictionary = {}
var gait:float=0.0
var movement_blend:float=0.0
var idle_clock:float=0.0
var current_profile:Dictionary={}
const SKINS:Array[Color]=[Color("#ecc0a1"),Color("#c68b65"),Color("#a46b4d"),Color("#805239")]
const SHIRTS:Array[Color]=[Color("#365f62"),Color("#bb7461"),Color("#747b54"),Color("#d0bf9e"),Color("#53516f")]
const HAIRS:Array[Color]=[Color("#282322"),Color("#49312b"),Color("#645046")]

func setup(shirt:Color,pants:Color,skin:Color,hair:Color,backpack:bool=false,gender:String="male",style:int=0) -> void:
	current_profile={"gender":gender,"shirt_color":shirt,"pants_color":pants,"skin_color":skin,"hair_color":hair,"style":style,"backpack":backpack}
	_construct(current_profile)

func apply_profile(profile:Dictionary,backpack:bool=true) -> void:
	var skin_i:int=clampi(int(profile.get("skin",1)),0,SKINS.size()-1)
	var shirt_i:int=clampi(int(profile.get("shirt",0)),0,SHIRTS.size()-1)
	var hair_i:int=clampi(int(profile.get("hair_color",0)),0,HAIRS.size()-1)
	setup(SHIRTS[shirt_i],Color("#343d49"),SKINS[skin_i],HAIRS[hair_i],backpack,str(profile.get("gender","male")),clampi(int(profile.get("hair",0)),0,2))

func _construct(profile:Dictionary) -> void:
	if is_instance_valid(model):
		remove_child(model)
		model.queue_free()
	pivots.clear()
	var gender:String=str(profile.get("gender","male"))
	var packed:PackedScene=load("res://assets/characters/female.glb" if gender=="female" else "res://assets/characters/male.glb") as PackedScene
	if packed==null: return
	model=packed.instantiate() as Node3D
	add_child(model)
	model.scale=Vector3.ONE*0.96
	var cache:Dictionary={}
	_style_node(model,profile,cache)

func _style_node(n:Node,profile:Dictionary,cache:Dictionary) -> void:
	var nn:String=str(n.name)
	if n is Node3D:
		for id in ["PivotArmL","PivotArmR","PivotForearmL","PivotForearmR","PivotThighL","PivotThighR","PivotShinL","PivotShinR","HeadPivot","TorsoPivot"]:
			if nn.begins_with(id):
				pivots[id]=n
		if nn.begins_with("HairShort"): n.visible=int(profile["style"])==0
		if nn.begins_with("HairWave"): n.visible=int(profile["style"])==1
		if nn.begins_with("HairLong"): n.visible=int(profile["style"])==2
		if nn.begins_with("Backpack") and not n is MeshInstance3D: n.visible=bool(profile["backpack"])
	if n is MeshInstance3D and n.mesh:
		for i in n.mesh.get_surface_count():
			var base:Material=n.mesh.surface_get_material(i)
			if base is StandardMaterial3D:
				var key:String=base.resource_name
				var category:String=""
				for candidate in ["Skin","Shirt","Pants","Hair"]:
					if key==candidate or key.begins_with(candidate+"."):category=candidate
				if category!="":
					if not cache.has(category):
						var mat:StandardMaterial3D=base.duplicate() as StandardMaterial3D
						match category:
							"Skin":mat.albedo_color=profile["skin_color"]
							"Shirt":mat.albedo_color=profile["shirt_color"]
							"Pants":mat.albedo_color=profile["pants_color"]
							"Hair":mat.albedo_color=profile["hair_color"]
						cache[category]=mat
					n.set_surface_override_material(i,cache[category])
	for child in n.get_children(): _style_node(child,profile,cache)

func _pose(id:String,angle:float,delta:float) -> void:
	if pivots.has(id):
		var pivot:Node3D=pivots[id]
		pivot.rotation.x=lerpf(pivot.rotation.x,angle,minf(1.0,delta*12.0))

func animate_walk(delta:float,speed:float) -> void:
	idle_clock+=delta
	movement_blend=lerpf(movement_blend,clampf(speed/3.2,0,1),minf(1.0,delta*9.0))
	gait+=delta*(2.5+speed*2.1)
	var stride:float=sin(gait)*movement_blend
	_pose("PivotArmL",stride*.49,delta)
	_pose("PivotArmR",-stride*.49,delta)
	_pose("PivotForearmL",-.10+absf(stride)*.19,delta)
	_pose("PivotForearmR",-.10+absf(stride)*.19,delta)
	_pose("PivotThighL",-stride*.60,delta)
	_pose("PivotThighR",stride*.60,delta)
	_pose("PivotShinL",maxf(0,stride)*.6,delta)
	_pose("PivotShinR",maxf(0,-stride)*.6,delta)
	position.y=absf(sin(gait))*movement_blend*.028 + sin(idle_clock*2.1)*.003
	if pivots.has("HeadPivot"):
		var head:Node3D=pivots["HeadPivot"]
		head.rotation.z=sin(idle_clock*1.6)*.014*(1-movement_blend)

func style_audit() -> Dictionary:
	var stack:Array[Node]=[]
	if is_instance_valid(model):stack.append(model)
	var hair_count:int=0
	var overrides:int=0
	var selected:String=""
	while not stack.is_empty():
		var n:Node=stack.pop_back()
		var name_text:String=str(n.name)
		if n is Node3D and not n is MeshInstance3D:
			for h in ["HairShort","HairWave","HairLong"]:
				if name_text.begins_with(h) and n.visible:
					hair_count+=1;selected=h
		if n is MeshInstance3D and n.mesh:
			for i in n.mesh.get_surface_count():
				if n.get_surface_override_material(i)!=null:overrides+=1
		for child in n.get_children():stack.append(child)
	return {"hair_count":hair_count,"selected":selected,"overrides":overrides}
