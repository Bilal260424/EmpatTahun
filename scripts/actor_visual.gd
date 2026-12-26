extends Node3D
class_name ActorVisual

var model: Node3D
var pivots: Dictionary = {}
var gait:float=0.0
var idle_shift:float=0.0
var movement_blend:float=0.0
var idle_clock:float=0.0
var current_profile:Dictionary={}
var face:Dictionary={}
var face_rest:Dictionary={}
var face_original:Dictionary={}
var face_variant:int=0
var carrying:bool=false
var garment_key:String="tee"
var visible_garment_groups:int=0
const OUTFITS:Array[String]=["tee","flannel","workshirt","tank","hoodie","blazer","blouse","apron","cardigan"]
const HAIR_STYLES:Array[String]=["HairShort","HairWave","HairLong","HairBun","HairHijab","HairCap"]
var mood:String="neutral"
var blink_clock:float=0.0
var face_update_clock:float=0.0
var social_pose:String="none"
var social_clock:float=0.0
var head_yaw:float=0.0
const SKINS:Array[Color]=[Color("#ecc0a1"),Color("#c68b65"),Color("#a46b4d"),Color("#805239")]
const SHIRTS:Array[Color]=[Color("#365f62"),Color("#bb7461"),Color("#747b54"),Color("#d0bf9e"),Color("#53516f")]
const HAIRS:Array[Color]=[Color("#282322"),Color("#49312b"),Color("#645046")]

func setup(shirt:Color,pants:Color,skin:Color,hair:Color,backpack:bool=false,gender:String="male",style:int=0,variant:int=0,design:Dictionary={}) -> void:
	current_profile={"gender":gender,"shirt_color":shirt,"pants_color":pants,"skin_color":skin,"hair_color":hair,"style":style,"backpack":backpack,"variant":variant,"outfit":"tee","accessories":[],"hero":false}
	for key in design:current_profile[key]=design[key]
	_construct(current_profile)

func apply_profile(profile:Dictionary,backpack:bool=true) -> void:
	var skin_i:int=clampi(int(profile.get("skin",1)),0,SKINS.size()-1)
	var shirt_i:int=clampi(int(profile.get("shirt",0)),0,SHIRTS.size()-1)
	var hair_i:int=clampi(int(profile.get("hair_color",0)),0,HAIRS.size()-1)
	var outfit:String=str(profile.get("outfit","tee"))
	var color:Color=SHIRTS[shirt_i] if outfit=="tee" or not StudentLife.CLOTHES.has(outfit) else Color(StudentLife.CLOTHES[outfit]["color"])
	setup(color,Color("#343d49"),SKINS[skin_i],HAIRS[hair_i],backpack,str(profile.get("gender","male")),clampi(int(profile.get("hair",0)),0,5),clampi(int(profile.get("face",0)),0,19),{"outfit":outfit,"accessories":profile.get("accessories",[])})

func _construct(profile:Dictionary) -> void:
	if is_instance_valid(model):
		remove_child(model)
		model.queue_free()
	pivots.clear();face.clear();face_rest.clear();face_original.clear();visible_garment_groups=0
	garment_key=str(profile.get("outfit","tee"))
	if garment_key not in OUTFITS:garment_key="tee"
	var gender:String=str(profile.get("gender","male"))
	var model_file:String="chaca_p3" if bool(profile.get("hero",false)) else ("female_p3" if gender=="female" else "male_p3")
	var packed:PackedScene=load("res://assets/characters/"+model_file+".glb") as PackedScene
	if packed==null: return
	model=packed.instantiate() as Node3D
	add_child(model)
	# Per-character silhouette: width, height, depth.
	var shapes:Array[Vector3]=[
		Vector3(1.00,.98,.96),Vector3(.96,.97,.98),Vector3(1.12,1.02,1.04),
		Vector3(.91,1.06,.94),Vector3(.94,.96,.93),Vector3(1.13,1.04,1.08),
		Vector3(.92,.95,.94),Vector3(1.02,1.00,1.02),Vector3(1.08,1.02,1.04),
		Vector3(.97,.98,.97),Vector3(1.09,.95,1.08),Vector3(1.06,.96,1.03),
		Vector3(1.15,1.01,1.12),Vector3(.96,1.00,.98),Vector3(1.12,1.04,1.08),
		Vector3(.94,1.05,.96),Vector3(.98,.97,.98),Vector3(.96,.98,.96),
		Vector3(1.08,1.02,1.03),Vector3(1.12,.98,1.08)]
	var body:Vector3=shapes[posmod(int(profile.get("variant",0)),shapes.size())]
	model.scale=body*0.96
	var cache:Dictionary={}
	_style_node(model,profile,cache)
	set_face_variant(int(profile.get("variant",0)))
	if pivots.has("HeadPivot"):
		CastFinishing.attach(pivots["HeadPivot"],int(profile.get("variant",0)),profile["hair_color"],bool(profile.get("hero",false)),int(profile.get("style",0)))
	if pivots.has("TorsoPivot"):
		CostumeDetails.attach(pivots["TorsoPivot"],bool(profile.get("hero",false)),garment_key)
		if bool(profile.get("hero",false)) and pivots.has("HeadPivot"):
			CastFinishing.chaca_details(pivots["TorsoPivot"],pivots["HeadPivot"])

func _style_node(n:Node,profile:Dictionary,cache:Dictionary) -> void:
	var nn:String=str(n.name)
	if n is Node3D:
		for id in ["PivotArmL","PivotArmR","PivotForearmL","PivotForearmR","PivotThighL","PivotThighR","PivotShinL","PivotShinR","HeadPivot","TorsoPivot"]:
			if nn.begins_with(id):
				pivots[id]=n
		for h in HAIR_STYLES:
			if nn.begins_with(h):n.visible=h==HAIR_STYLES[clampi(int(profile["style"]),0,HAIR_STYLES.size()-1)]
		if nn.begins_with("Outfit_") and not n is MeshInstance3D:
			n.visible=nn.split("_")[1]==garment_key
			if n.visible:visible_garment_groups+=1
		if nn.begins_with("Acc_") and not n is MeshInstance3D:
			n.visible=nn.split("_")[1] in profile.get("accessories",[])
		if nn.begins_with("Backpack") and not n is MeshInstance3D: n.visible=bool(profile["backpack"])
	if n is MeshInstance3D and n.mesh:
		n.visibility_range_end=36.0
		if nn.begins_with("Eye") or nn.begins_with("Iris") or nn.begins_with("Brow") or nn.begins_with("Acc_"):
			n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for part in ["HeadSkin","EyeL","EyeR","IrisL","IrisR","BrowL","BrowR","NoseBridge","NoseTip","Mouth","EarL","EarR"]:
			if nn.begins_with(part):
				face[part]=n
				face_rest[part]={"position":n.position,"scale":n.scale,"rotation":n.rotation}
				face_original[part]=face_rest[part].duplicate()
		for i in n.mesh.get_surface_count():
			var base:Material=n.mesh.surface_get_material(i)
			if base is StandardMaterial3D:
				var key:String=base.resource_name
				var category:String=""
				for candidate in ["Skin","ShirtTrim","Shirt","Pants","Hair"]:
					if key==candidate or key.begins_with(candidate+"."):category=candidate
				if category!="":
					if not cache.has(category):
						var mat:StandardMaterial3D=base.duplicate() as StandardMaterial3D
						match category:
							"Skin":mat.albedo_color=profile["skin_color"]
							"Shirt":mat.albedo_color=profile["shirt_color"]
							"ShirtTrim":mat.albedo_color=Color(profile["shirt_color"]).darkened(.25)
							"Pants":mat.albedo_color=profile["pants_color"]
							"Hair":mat.albedo_color=profile["hair_color"]
						cache[category]=mat
					n.set_surface_override_material(i,cache[category])
	for child in n.get_children(): _style_node(child,profile,cache)

func set_face_variant(value:int)->void:
	face_variant=posmod(value,20)
	# Original modular head variants. All reusable meshes; no extra GLBs.
	var face_width:float=float([1.0,.96,1.10,.91,1.04,1.13,.89,1.07,.94,1.02,1.08,.93,.99,1.12,.95,1.01,.90,1.05,.98,1.11][face_variant])
	var eye_width:float=float([1.0,1.12,.86,1.05,.91,1.10,.92,1.03,1.08,.98][face_variant%10])
	var nose_size:float=float([1.0,.85,1.20,.96,1.08,1.12,.88,1.18,.93,1.06][face_variant%10])
	if pivots.has("HeadPivot"):
		pivots["HeadPivot"].scale=Vector3(face_width,1.0+(face_variant%3-1)*.035,1.0)
	for key in face:
		var n:Node3D=face[key]
		var rest:Dictionary=face_original[key]
		n.position=rest["position"]
		n.scale=rest["scale"]
		if key.begins_with("Eye") or key.begins_with("Iris"):
			n.scale.x*=eye_width
			n.position.x*=.96+float(face_variant%4)*.03
		if key=="HeadSkin" and n is MeshInstance3D:
			FaceSculpt.apply(n as MeshInstance3D,face_variant)
		if key.begins_with("Nose"):n.scale*=Vector3(nose_size,1.0,nose_size)
		if key.begins_with("Ear"):n.scale*=1.0+float(face_variant%3-1)*.09
		face_rest[key]={"position":n.position,"scale":n.scale,"rotation":n.rotation}

func _sculpt_jaw(part:MeshInstance3D, jaw:float)->void:
	# Work on a private mesh; never alter the shared imported GLB.
	if not part.has_meta("jaw_source"):part.set_meta("jaw_source",part.mesh)
	var source:Mesh=part.get_meta("jaw_source") as Mesh
	if source==null:return
	var bounds:AABB=source.get_aabb()
	if bounds.size.y<0.0001:return
	var result:ArrayMesh=ArrayMesh.new()
	for surface in range(source.get_surface_count()):
		var arrays:Array=source.surface_get_arrays(surface)
		if arrays.is_empty() or arrays[Mesh.ARRAY_VERTEX]==null:return
		var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
		for i in range(vertices.size()):
			var v:Vector3=vertices[i]
			var h:float=clampf((v.y-bounds.position.y)/bounds.size.y,0.0,1.0)
			var weight:float=1.0-smoothstep(.12,.55,h)
			v.x=bounds.get_center().x+(v.x-bounds.get_center().x)*lerpf(1.0,jaw,weight)
			vertices[i]=v
		arrays[Mesh.ARRAY_VERTEX]=vertices
		result.add_surface_from_arrays(source.surface_get_primitive_type(surface),arrays)
		result.surface_set_material(surface,source.surface_get_material(surface))
	part.mesh=result

func set_social_pose(value:String)->void:
	if value==social_pose:return
	social_pose=value
	social_clock=0.0

func set_mood(value:String)->void:
	mood=value

func set_backpack_visible(value:bool)->void:
	if is_instance_valid(model):_set_backpack_nodes(model,value)

func _set_backpack_nodes(node:Node,value:bool)->void:
	if node is Node3D and str(node.name).begins_with("Backpack") and not node is MeshInstance3D:
		node.visible=value and bool(current_profile.get("backpack",false))
	for child in node.get_children():_set_backpack_nodes(child,value)

func update_expression(delta:float)->void:
	blink_clock+=delta
	face_update_clock+=delta
	if face_update_clock<.08:return
	face_update_clock=0.0
	var blink:bool=fmod(blink_clock+float(face_variant)*.37,3.4)<.13
	var worried:bool=mood in ["hungry","thirsty"]
	var tired:bool=mood=="tired"
	for key in face:
		var n:Node3D=face[key]
		var rest:Dictionary=face_rest[key]
		var base:Vector3=rest["scale"]
		if key.begins_with("Eye") or key.begins_with("Iris"):
			n.scale.y=base.y*(.08 if blink else (.54 if tired else (.84 if worried else 1.0)))
		elif key.begins_with("Brow"):
			var side:float=-1.0 if key.ends_with("L") else 1.0
			n.rotation.z=float(rest["rotation"].z)+side*(.24 if worried else (-.06 if mood=="happy" else 0.0))
			n.position.y=float(rest["position"].y)+.006 if worried else float(rest["position"].y)
		elif key=="Mouth":
			n.scale.x=base.x*(1.25 if mood=="happy" else (.72 if worried else 1.0))
			n.scale.y=base.y*(1.6 if mood=="thirsty" else (.72 if tired else 1.0))
			n.position.y=float(rest["position"].y)+(.009 if mood=="happy" else (-.005 if worried else 0.0))

func _pose(id:String,angle:float,delta:float) -> void:
	if pivots.has(id):
		var pivot:Node3D=pivots[id]
		pivot.rotation.x=lerpf(pivot.rotation.x,angle,minf(1.0,delta*12.0))

func animate_walk(delta:float,speed:float) -> void:
	idle_clock+=delta
	social_clock+=delta
	update_expression(delta)
	movement_blend=lerpf(movement_blend,clampf(speed/4.75,0,1),minf(1.0,delta*9.0))
	gait+=speed*delta*3.65
	idle_shift=sin(idle_clock*1.35)*0.018*(1.0-movement_blend)
	var run_blend:float=clampf((speed-3.35)/1.25,0.0,1.0)
	var stride:float=sin(gait)*movement_blend*(1.0+run_blend*.22)
	_pose("TorsoPivot",-run_blend*.10,delta)
	_pose("PivotArmL",.28 if carrying else stride*(.49+run_blend*.13),delta)
	_pose("PivotArmR",.54 if carrying else -stride*(.49+run_blend*.13),delta)
	_pose("PivotForearmL",.55 if carrying else -.10+absf(stride)*.19,delta)
	_pose("PivotForearmR",1.06 if carrying else -.10+absf(stride)*.19,delta)
	_pose("PivotThighL",-stride*.60,delta)
	_pose("PivotThighR",stride*.60,delta)
	_pose("PivotShinL",maxf(0,stride)*.6,delta)
	_pose("PivotShinR",maxf(0,-stride)*.6,delta)
	# Social gestures blend back to the locomotion pose, never interrupt walking.
	if social_pose!="none" and speed<.15:
		var blend:float=minf(1.0,social_clock*4.0)
		if social_pose=="greet":
			var greet_weight:float=blend*(1.0-smoothstep(1.2,2.2,social_clock))
			var wave:float=sin(social_clock*7.0)*.16
			_pose("PivotArmR",(1.95+wave)*greet_weight,delta)
			_pose("PivotForearmR",.55*greet_weight,delta)
			if pivots.has("PivotArmR"):
				pivots["PivotArmR"].rotation.z=-.55*greet_weight
		elif social_pose=="talk":
			_pose("PivotForearmL",.18+sin(social_clock*2.8)*.09,delta)
			_pose("PivotArmL",.13+sin(social_clock*2.8)*.05,delta)
	if (social_pose!="greet" or speed>=.15) and pivots.has("PivotArmR"):
		pivots["PivotArmR"].rotation.z=lerpf(pivots["PivotArmR"].rotation.z,0.0,minf(1.0,delta*6.0))
	position.y=absf(sin(gait))*movement_blend*.028 + sin(idle_clock*2.1)*.003
	if pivots.has("TorsoPivot"):
		var torso:Node3D=pivots["TorsoPivot"]
		torso.rotation.z=idle_shift+cos(gait)*movement_blend*.025
	for arm_id:String in ["PivotArmL","PivotArmR"]:
		if pivots.has(arm_id):
			var arm:Node3D=pivots[arm_id]
			var side:float=1.0 if arm_id=="PivotArmL" else -1.0
			var target_z:float=side*(.045+movement_blend*.025)
			if arm_id=="PivotArmR" and social_pose=="greet" and speed<.15:
				var weight:float=minf(1.0,social_clock*4.0)*(1.0-smoothstep(1.2,2.2,social_clock))
				target_z-=.55*weight
			arm.rotation.z=lerpf(arm.rotation.z,target_z,minf(1.0,delta*6.0))
	if pivots.has("HeadPivot"):
		var head:Node3D=pivots["HeadPivot"]
		var speaking:float=1.0 if social_pose=="talk" and speed<.15 else 0.0
		var target_yaw:float=sin(social_clock*1.7)*.12*speaking
		head_yaw=lerpf(head_yaw,target_yaw,minf(1.0,delta*4.0))
		head.rotation.y=head_yaw
		head.rotation.z=sin(idle_clock*1.6)*.014*(1-movement_blend)+speaking*sin(social_clock*2.2)*.035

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
			for h in HAIR_STYLES:
				if name_text.begins_with(h) and n.visible:
					hair_count+=1;selected=h
		if n is MeshInstance3D and n.mesh:
			for i in n.mesh.get_surface_count():
				if n.get_surface_override_material(i)!=null:overrides+=1
		for child in n.get_children():stack.append(child)
	return {"hair_count":hair_count,"selected":selected,"overrides":overrides}
