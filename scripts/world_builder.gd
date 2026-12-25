extends Node3D
class_name Neighborhood

var marks:Dictionary={}
var materials:Dictionary={}
var roots:Dictionary={}
var target_root:Node3D
var traffic:Array=[]
var walkers:Array=[]
var books:Dictionary={}
var decor_nodes:Dictionary={}
var static_batched:int=0
var static_batches:int=0
var reduced_detail:bool=false
const SIGN_FONT:Font=preload("res://assets/fonts/SignSans.ttf")
var zone:String="outside"
const MALE_CENTER:float=46.0
const FEMALE_CENTER:float=66.0

func build() -> void:
	for id in ["outside","male","female"]:
		var root:=Node3D.new()
		root.name="Zone_"+id
		add_child(root)
		roots[id]=root
	target_root=roots["outside"]
	build_street()
	target_root=roots["male"]
	build_dorm("male",MALE_CENTER,Color("#bfccbd"))
	target_root=roots["female"]
	build_dorm("female",FEMALE_CENTER,Color("#d4c1b6"))
	batch_static_geometry()
	set_zone("outside")

func set_zone(id:String) -> void:
	zone=id
	for key in roots: roots[key].visible=(key==zone)

func spawn_at(id:String) -> Vector3:
	if id=="male": return Vector3(MALE_CENTER,0.13,3.55)
	if id=="female": return Vector3(FEMALE_CENTER,0.13,3.55)
	return Vector3(-3.4,0.13,13.7)

func bed_at(id:String) -> Vector3:
	var cx:float=MALE_CENTER if id=="male" else FEMALE_CENTER
	return Vector3(cx-3.55,0.13,2.65)

func exit_at(id:String) -> Vector3:
	return Vector3(-4.75,0.13,9.0 if id=="male" else -0.3)

func build_street() -> void:
	# Tight, irregular lanes and commercial fronts, not the actual Dramaga layout.
	box_at(Vector3(0,-.25,0),Vector3(42,.5,55),Color("#ada896"),true,"paver",5.0)
	box_at(Vector3(0,.008,0),Vector3(5.1,.028,54),Color("#a9aaa3"),false,"asphalt",7.0)
	for x:float in [-2.83,2.83]:
		box_at(Vector3(x,.017,0),Vector3(.53,.047,54),Color("#d4c9b4"),false,"paver",8.0)
		box_at(Vector3(x+.24*signf(x),.008,0),Vector3(.08,.02,53),Color("#5f6966"))
	for z:float in [-9.5,12.2]:
		for j in range(5):
			box_at(Vector3(-1.9+j*.9,.032,z),Vector3(.62,.02,.55),Color("#d3cbb2"))
	# Compact main compound: two separate buildings and a communal walkway.
	house(Vector3(-10,0,9.0),Vector2(7.7,7.3),Color("#d5d5c5"),"KOS BONE • PUTRA",true,2)
	house(Vector3(-10,0,-.3),Vector2(7.7,7.3),Color("#ded1c6"),"KOS BONE • PUTRI",true,2)
	marks["entry_male"]=Vector3(-5.42,0,9.0)
	marks["entry_female"]=Vector3(-5.42,0,-.3)
	box_at(Vector3(-4.8,.10,4.3),Vector3(1.5,.18,3.0),Color("#c5bc99"),false,"paver",2.0)
	box_at(Vector3(-3.42,1.0,3.30),Vector3(.12,2,.12),Color("#6c7168"),false,"metal")
	box_at(Vector3(-3.42,1.0,5.50),Vector3(.12,2,.12),Color("#6c7168"),false,"metal")
	board(Vector3(-3.42,2.24,4.4),Vector3(.12,.79,2.8),"KOS BONE",Color("#35564f"),Color("#f0dfb7"),.011,PI/2)
	# Fence and small courtyard objects.
	for z in range(-4,15,2):
		if z in [2,4,6,12,14]: continue
		box_at(Vector3(-3.45,.45,float(z)),Vector3(.14,.9,1.7),Color("#a9a591"),true,"plaster")
	for z:float in [-2.5,7.5,11.9]:
		box_at(Vector3(-4.2,.17,z),Vector3(.78,.34,.74),Color("#998679"),false,"brick")
		plant(Vector3(-4.2,.32,z),.5)
	bench(Vector3(-5.0,0,4.0),true)
	# Front-of-house food vendors on the opposite side of the road.
	shop(Vector3(6.55,0,4.1),Vector2(6.4,5.8),Color("#d9bf92"),"WARTEG RATNA",Color("#557060"),true)
	shop(Vector3(6.45,0,-4.0),Vector2(6.2,5.5),Color("#ccd2c2"),"WARUNG MADURA",Color("#81795d"),false)
	# Distinct storefronts; shells only, with abstract original signs.
	house(Vector3(7.1,0,14.4),Vector2(7.1,6.6),Color("#bdc9bd"),"INDOAPRIL",false,1)
	shop(Vector3(6.5,0,-17.8),Vector2(6.2,4.8),Color("#c9c8bd"),"BIMO ELEKTRONIK",Color("#364e60"),false,true)
	house(Vector3(-8.6,0,-13.4),Vector2(6.5,5.9),Color("#d4c4a6"),"ALFAMADA",true,1)
	# Street UMKM carts.
	cart(Vector3(3.8,0,-12.0),"KIOS JAJAN",Color("#a46d4f"))
	cart(Vector3(-3.85,0,19.4),"KOPI SEDUH",Color("#637d70"))
	cart(Vector3(3.75,0,20.1),"JAJANAN",Color("#ac966b"))
	marks["kiosk"]=Vector3(3.20,0,-12.0)
	# Dense context, irregular masses and narrow alleys, rather than open grass.
	for data in [
		[Vector3(-17.5,0,-9.0),Vector2(5.8,7.0),Color("#c5bba2"),1],
		[Vector3(-17.4,0,1.0),Vector2(5.7,8.0),Color("#b3bcae"),2],
		[Vector3(-17.2,0,12.2),Vector2(5.5,7.0),Color("#d4c5b2"),1],
		[Vector3(-10.2,0,19.2),Vector2(6.4,5.6),Color("#bfc9b4"),1],
		[Vector3(-10.0,0,-23.2),Vector2(6.5,6.2),Color("#cbc1ad"),2],
		[Vector3(14.1,0,-18.4),Vector2(6.5,7.8),Color("#b7c5b5"),1],
		[Vector3(14.0,0,-8.1),Vector2(6.3,6.6),Color("#cdc1b0"),2],
		[Vector3(13.9,0,1.0),Vector2(6.6,7.1),Color("#d0c5a9"),1],
		[Vector3(14.3,0,13.2),Vector2(6.6,7.5),Color("#c3c9bb"),2],
		[Vector3(7.2,0,-22.4),Vector2(6.1,6.1),Color("#b7bbae"),1],
		[Vector3(14.3,0,23.2),Vector2(6.4,5.0),Color("#caba9d"),1]]:
		house(data[0],data[1],data[2],"",true,int(data[3]))
	for z:float in [-23.5,23.2]:
		box_at(Vector3(0,.5,z+signf(z)*2.9),Vector3(41,1,.4),Color("#869784"),true,"plaster",6.0)
	for x:float in [-20.6,20.6]:
		box_at(Vector3(x,.65,0),Vector3(.32,1.3,54.6),Color("#83917c"),true,"plaster",8.0)
	# Storefront awnings, bins, gallon racks, motorbike park, drain.
	for at:Vector3 in [Vector3(3.25,0,7.8),Vector3(3.22,0,-7.8),Vector3(-3.2,0,15.5),Vector3(3.3,0,-17.2),Vector3(-3.9,0,-8.1),Vector3(3.4,0,17.3)]:
		var parked:=bike(at,Color("#526663"),false)
		parked.rotation.y=PI/2.0
	for p:Vector3 in [Vector3(3.75,0,-2.0),Vector3(-4.0,0,11.4),Vector3(3.65,0,9.5)]:
		box_at(p+Vector3(0,.34,0),Vector3(.33,.68,.35),Color("#7c8172"),false,"metal")
	for z:float in [-17.0,-5.0,7.0,18.0]:
		pole(Vector3(-3.1,0,z))
	for i in range(3):
		var z0:float=[-17.0,-5.0,7.0][i]
		var z1:float=[-5.0,7.0,18.0][i]
		rod(Vector3(-3.1,3.6,z0),Vector3(-3.1,3.4,(z0+z1)*.5),.012,Color("#3f4844"))
		rod(Vector3(-3.1,3.4,(z0+z1)*.5),Vector3(-3.1,3.6,z1),.012,Color("#3f4844"))
	# Tropical greenery clusters only where space permits.
	for at:Vector3 in [Vector3(-18.8,0,18),Vector3(18.2,0,8.6),Vector3(-14.6,0,-18.0),Vector3(18.0,0,-18.5)]:
		tree(at)
	# Road-level traffic with alternating lanes; lightweight models and slowdown.
	var colors:Array[Color]=[Color("#4f6971"),Color("#965f4a"),Color("#606b57"),Color("#a59a70"),Color("#53585b"),Color("#986f65"),Color("#607f75"),Color("#485e6a")]
	for i in range(8):
		var direction:float=1.0 if i%2==0 else -1.0
		var lane:float=-.92 if direction<0 else .92
		var n:=bike(Vector3(lane,0,-22.0+i*6.1),colors[i],true)
		n.rotation.y=0.0 if direction<0 else PI
		traffic.append({"node":n,"direction":direction,"speed":3.0+(i%3)*.7,"lane":lane})
	# Lightweight public pedestrians follow the narrow pavements.
	for i in range(4):
		var walker:=ActorVisual.new()
		walker.setup(Color("#a98f75") if i%2==0 else Color("#5d7a70"),Color("#414b4d"),Color("#c08a67"),Color("#322925"),i%2==0,"female" if i%2==1 else "male",i%3)
		target_root.add_child(walker)
		var lane:float=-2.75 if i%2==0 else 2.75
		walker.position=Vector3(lane,0,-16.0+i*10.0)
		var direction:float=1.0 if i%2==0 else -1.0
		walker.rotation.y=PI if direction>0 else 0.0
		walkers.append({"node":walker,"direction":direction,"speed":1.08+(i%3)*.17})
	box_at(Vector3(-2.15,1.25,-23.2),Vector3(.12,2.5,.12),Color("#67716c"),false,"metal")
	board(Vector3(-2.15,2.5,-23.2),Vector3(2.5,.45,.10),"INSTITUT BUITENZORG →",Color("#44685d"),Color("#f3e5c9"),.0045)

func build_dorm(id:String,cx:float,wall:Color) -> void:
	box_at(Vector3(cx,-.23,0),Vector3(11.4,.45,10.2),Color("#e0d9c8"),true,"tile",3.5)
	# Solid roof and raised walls; one inexpensive local ceiling light.
	box_at(Vector3(cx,2.83,0),Vector3(11.65,.18,10.35),Color("#ded9c9"),true,"plaster",3)
	var light:=OmniLight3D.new()
	light.position=Vector3(cx,2.55,1.5)
	light.light_color=Color("#fff1d5")
	light.light_energy=.95
	light.omni_range=8.0
	light.shadow_enabled=false
	target_root.add_child(light)
	for x:float in [-5.6,5.6]:
		box_at(Vector3(cx+x,1.4,0),Vector3(.18,2.8,10.0),wall,true,"plaster",2.0)
	box_at(Vector3(cx,1.4,-4.95),Vector3(11.1,2.8,.18),wall,true,"plaster",2.0)
	for side:float in [-1,1]:
		box_at(Vector3(cx+side*3.28,1.4,4.95),Vector3(4.58,2.8,.18),wall,true,"plaster",2)
	box_at(Vector3(cx,2.43,4.95),Vector3(1.98,.74,.18),wall,true,"plaster")
	box_at(Vector3(cx,1.04,4.95),Vector3(1.7,2.08,.16),Color("#8c765f"),true,"wood")
	box_at(Vector3(cx+.61,1.03,4.82),Vector3(.12,.08,.12),Color("#d6c190"))
	# Two-room rows surrounding a shared corridor. Open doors.
	for x:float in [-1.30,1.30]:
		for z:float in [-4.35,-.55,.55,4.35]:
			box_at(Vector3(cx+x,1.4,z),Vector3(.18,2.8,1.1),wall,true,"plaster")
		for z:float in [-2.55,2.55]:
			door_frame(Vector3(cx+x,0,z),x>0)
			box_at(Vector3(cx+x,2.43,z),Vector3(.18,.74,2.7),wall,true,"plaster")
	for side:float in [-1.0,1.0]:
		box_at(Vector3(cx+side*3.45,1.4,0),Vector3(4.3,2.8,.18),wall,true,"plaster",2.0)
	# Player room at west/south; other rooms and common areas furnished.
	for z:float in [-2.7,2.7]:
		bed(Vector3(cx-4.72,0,z+0.45),Color("#758f8b") if id=="male" else Color("#b78c86"))
		desk(Vector3(cx-3.3,0,z-1.1))
		box_at(Vector3(cx-4.85,.80,z-1.15),Vector3(.80,1.6,.70),Color("#bd9b78"),true,"wood")
	bed(Vector3(cx+4.65,0,-2.5),Color("#8493a3"))
	desk(Vector3(cx+3.05,0,-3.6))
	# Shared lounge and laundry corner.
	box_at(Vector3(cx+4.05,.37,3.6),Vector3(2.25,.74,.75),Color("#a39a83"),true,"wood")
	box_at(Vector3(cx+4.05,.88,3.89),Vector3(2.25,.55,.18),Color("#817f70"))
	box_at(Vector3(cx+3.3,.36,2.0),Vector3(1.2,.72,.72),Color("#bba37d"),true,"wood")
	for x:float in [2.7,4.3]:
		box_at(Vector3(cx+x,.22,1.2),Vector3(.42,.44,.42),Color("#7b8d83"))
	box_at(Vector3(cx+4.96,.55,1.25),Vector3(.68,1.1,.65),Color("#c4c9c6"),true,"metal")
	# Bedding, rug, suitcase, personal desk details.
	box_at(Vector3(cx-3.15,.055,2.75),Vector3(1.7,.035,1.2),Color("#a7a68c"),false,"wood")
	box_at(Vector3(cx-2.8,.20,3.5),Vector3(.70,.40,.35),Color("#a2774f"),false,"wood")
	box_at(Vector3(cx-2.8,.42,3.5),Vector3(.28,.04,.08),Color("#3b4b4a"))
	board(Vector3(cx,2.35,4.82),Vector3(1.85,.36,.08),"GEDUNG PUTRA" if id=="male" else "GEDUNG PUTRI",Color("#3e6158"),Color("#f3e6ca"),.005,PI)
	# The room and hallway labels are functional waypoint cues.
	board(Vector3(cx-1.2,2.34,2.55),Vector3(.08,.30,1.22),"KAMAR KAMU",Color("#4a6156"),Color("#f4e7c6"),.0045,PI/2)
	board(Vector3(cx+1.20,2.34,2.55),Vector3(.08,.30,1.38),"RUANG BERSAMA",Color("#4a6156"),Color("#f4e7c6"),.0045,-PI/2)
	marks["exit_"+id]=Vector3(cx,0,4.35)
	marks["suitcase_"+id]=Vector3(cx-2.8,0,3.5)
	marks["bed_"+id]=Vector3(cx-4.3,0,2.95)
	marks["desk_"+id]=Vector3(cx-3.3,0,1.6)
	books[id]=box_at(Vector3(cx-3.68,.86,1.77),Vector3(.24,.06,.30),Color("#b88b61"),false,"wood")
	books[id].visible=false
	marks["lounge_"+id]=Vector3(cx+3.25,0,2.5)
	marks["decor_"+id]=Vector3(cx-2.15,0,2.6)
	build_decor(id,cx)

func mat(color:Color,tex:String="",tiling:float=1.0) -> StandardMaterial3D:
	var key:String=color.to_html()+"_"+tex+"_"+str(tiling)
	if not materials.has(key):
		var m:=StandardMaterial3D.new()
		m.albedo_color=color
		m.roughness=.88
		if tex!="":
			var t:Texture2D=load("res://assets/textures/"+tex+".png") as Texture2D
			m.albedo_texture=t
			m.uv1_scale=Vector3(tiling,tiling,1)
			var normal_tex:Texture2D=load("res://assets/textures/"+tex+"_normal.png") as Texture2D
			m.normal_enabled=normal_tex!=null
			m.normal_texture=normal_tex
			m.normal_scale=.28
		materials[key]=m
	return materials[key]

func box_at(at:Vector3,size:Vector3,color:Color,solid:bool=false,tex:String="",tiling:float=1.0,parent:Node3D=null) -> MeshInstance3D:
	var parent_node:Node3D=target_root if parent==null else parent
	var m:=MeshInstance3D.new()
	var mesh:=BoxMesh.new()
	mesh.size=size
	m.mesh=mesh
	m.material_override=mat(color,tex,tiling)
	parent_node.add_child(m)
	m.position=at
	if solid:
		var body:=StaticBody3D.new()
		var coll:=CollisionShape3D.new()
		var shape:=BoxShape3D.new()
		shape.size=size
		coll.shape=shape
		body.add_child(coll)
		parent_node.add_child(body)
		body.position=at
	return m

func sphere_at(at:Vector3,size:Vector3,color:Color,parent:Node3D=null) -> MeshInstance3D:
	var host:Node3D=target_root if parent==null else parent
	var m:=MeshInstance3D.new()
	var sphere:=SphereMesh.new()
	sphere.radius=.5
	sphere.height=1.0
	sphere.radial_segments=9
	sphere.rings=5
	m.mesh=sphere
	m.material_override=mat(color)
	host.add_child(m)
	m.position=at
	m.scale=size
	return m

func cylinder_at(at:Vector3,radius:float,height:float,color:Color,parent:Node3D=null) -> MeshInstance3D:
	var host:Node3D=target_root if parent==null else parent
	var m:=MeshInstance3D.new()
	var shape:=CylinderMesh.new()
	shape.top_radius=radius
	shape.bottom_radius=radius
	shape.height=height
	shape.radial_segments=10
	m.mesh=shape
	m.material_override=mat(color)
	host.add_child(m)
	m.position=at
	return m

func rod(a:Vector3,b:Vector3,r:float,color:Color) -> void:
	var c:=cylinder_at((a+b)*.5,r,a.distance_to(b),color)
	c.quaternion=Quaternion(Vector3.UP,(b-a).normalized())

func sign_at(at:Vector3,value:String,color:Color,pixel:float=.009,yaw:float=0.0) -> void:
	var label:=Label3D.new()
	label.text=value
	label.font=SIGN_FONT
	label.font_size=40
	label.pixel_size=pixel
	label.billboard=BaseMaterial3D.BILLBOARD_DISABLED
	label.modulate=color
	label.outline_size=1
	label.no_depth_test=false
	target_root.add_child(label)
	label.position=at
	label.rotation.y=yaw

func board(at:Vector3,size:Vector3,value:String,color:Color,text_color:Color,pixel:float=.010,yaw:float=0.0) -> void:
	box_at(at,size,color)
	var face_size:float=size.x if absf(cos(yaw))>.5 else size.z
	var adjusted:float=minf(pixel,minf(face_size/(maxf(1.0,float(value.length()))*27.0),size.y/55.0))
	var thickness:float=size.z if absf(cos(yaw))>.5 else size.x
	sign_at(at+Vector3(0,0,thickness*.5+.012).rotated(Vector3.UP,yaw),value,text_color,adjusted,yaw)

func house(at:Vector3,size:Vector2,color:Color,value:String,front_east:bool,levels:int) -> void:
	var h:float=2.65*levels
	box_at(at+Vector3(0,h*.5,0),Vector3(size.x,h,size.y),color,true,"plaster",maxf(size.x/3,1.0))
	var front:float=(size.x*.5+.03)*(1 if front_east else -1)
	box_at(at+Vector3(front,.10,0),Vector3(.9,.20,size.y-.15),Color("#b9b4a3"),false,"paver",2.5)
	for f in range(levels):
		var y:float=1.25+f*2.65
		for z:float in [-size.y*.32,size.y*.32]:
			box_at(at+Vector3(front,y,z),Vector3(.14,1.04,1.18),Color("#b4aca0"),false,"wood")
			box_at(at+Vector3(front+signf(front)*.09,y,z),Vector3(.06,.80,.92),Color("#637b76"))
			box_at(at+Vector3(front+signf(front)*.13,y,z),Vector3(.045,.85,.045),Color("#ded7c5"))
		if f>0:
			box_at(at+Vector3(front,.15+f*2.65,0),Vector3(.85,.22,size.y),Color("#beb5a3"),false,"plaster")
			for z:float in [-size.y*.4,0.0,size.y*.4]:
				box_at(at+Vector3(front+signf(front)*.42,f*2.65+.67,z),Vector3(.08,1.0,.08),Color("#798981"))
			box_at(at+Vector3(front+signf(front)*.43,f*2.65+1.15,0),Vector3(.09,.09,size.y),Color("#89998c"))
	box_at(at+Vector3(front,.99,0),Vector3(.15,1.98,1.22),Color("#8a755b"),false,"wood")
	box_at(at+Vector3(front+signf(front)*.085,1.05,.25),Vector3(.07,.08,.10),Color("#d2b184"))
	for side:float in [-1,1]:
		var roof:=box_at(at+Vector3(side*size.x*.255,h+.42,0),Vector3(size.x*.57,.18,size.y+.45),Color("#c7a086"),false,"roof",3.0)
		roof.rotation_degrees.z=-side*16.0
	if value!="":
		board(at+Vector3(front+signf(front)*.04,2.37,0),Vector3(.19,.48,minf(size.y-.2,3.5)),value,Color("#527165") if front_east else Color("#655f4d"),Color("#f1e6c8"),.0095,PI/2 if front_east else -PI/2)

func shop(at:Vector3,size:Vector2,color:Color,title:String,awning:Color,food:bool,electronics:bool=false) -> void:
	var edge:float=-size.x*.5
	box_at(at+Vector3(0,.09,0),Vector3(size.x,.18,size.y),Color("#d4c9b4"),false,"tile",2)
	box_at(at+Vector3(size.x*.5,1.2,0),Vector3(.2,2.4,size.y),color,true,"plaster",2)
	for z:float in [-size.y*.5,size.y*.5]: box_at(at+Vector3(0,1.2,z),Vector3(size.x,2.4,.2),color,true,"plaster",2)
	box_at(at+Vector3(0,2.53,0),Vector3(size.x+.25,.18,size.y+.25),Color("#a2b0a7"),false,"metal",2)
	box_at(at+Vector3(edge-.2,2.47,0),Vector3(1.25,.14,size.y+.2),awning,false,"metal",2)
	board(at+Vector3(edge-.31,2.35,0),Vector3(.11,.45,size.y-.4),title,awning,Color("#f1dfba"),.009,-PI/2)
	box_at(at+Vector3(edge+1.05,.61,-.72),Vector3(.78,1.22,2.9),Color("#b28c68"),true,"wood")
	box_at(at+Vector3(edge+1.05,1.25,-.72),Vector3(.94,.11,3.05),Color("#eee3c6"),false,"tile")
	if food:
		for j in range(4):
			box_at(at+Vector3(edge+1.05,1.34,-1.78+j*.70),Vector3(.60,.10,.53),Color("#67756f"))
			sphere_at(at+Vector3(edge+1.05,1.45,-1.78+j*.70),Vector3(.40,.18,.35),Color("#c49b58") if j%2==0 else Color("#709461"))
	else:
		for z:float in [-1.7,0,1.7]:
			box_at(at+Vector3(2.1,1.0,z),Vector3(.6,2.0,1.4),Color("#a2a597"),true,"wood")
			for y:float in [.4,.95,1.45]:
				for j in range(4):
					box_at(at+Vector3(1.78,y,z-.5+j*.32),Vector3(.22,.24,.22),Color("#bf9e61") if j%2==0 else Color("#94a99a"))
	if electronics:
		# Compact display table with lamp, electronics boxes and a wall clock.
		box_at(at+Vector3(.9,.63,1.4),Vector3(1.4,1.25,.68),Color("#89939a"),true,"metal")
		for i in range(3):
			box_at(at+Vector3(.9+float(i-1)*.44,1.4,1.4),Vector3(.34,.26,.27),Color("#c5c9c5") if i%2==0 else Color("#758b99"))
	if food:
		for z:float in [1.55,-1.90]:
			desk(at+Vector3(1.15,0,z))
			for side:float in [-1,1]:
				box_at(at+Vector3(1.15+side*.6,.22,z),Vector3(.43,.44,.43),Color("#70877c"))

func door_frame(at:Vector3,sideways:bool) -> void:
	for z:float in [-.75,.75]:
		box_at(at+Vector3(0,.98,z),Vector3(.20,1.96,.085),Color("#91846e"),false,"wood")
	box_at(at+Vector3(0,1.98,0),Vector3(.20,.10,1.58),Color("#91846e"),false,"wood")
	# Open hinged leaf against the inside wall; no obstruction to the corridor.
	var side:float=1.0 if sideways else -1.0
	box_at(at+Vector3(side*.69,.95,-.75),Vector3(1.32,1.90,.09),Color("#a58a6e"),true,"wood")
	box_at(at+Vector3(side*1.19,1.0,-.68),Vector3(.12,.08,.06),Color("#d1bc91"))

func bed(at:Vector3,color:Color) -> void:
	box_at(at+Vector3(0,.22,0),Vector3(.98,.44,1.9),Color("#aa8967"),true,"wood")
	box_at(at+Vector3(0,.51,0),Vector3(.93,.20,1.84),Color("#e2ddd0"))
	box_at(at+Vector3(0,.62,.20),Vector3(.94,.08,1.3),color)
	box_at(at+Vector3(0,.66,-.64),Vector3(.70,.15,.39),Color("#e4dfd0"))
	box_at(at+Vector3(0,.60,-.96),Vector3(.98,1.08,.09),Color("#b19a77"),false,"wood")

func desk(at:Vector3) -> void:
	box_at(at+Vector3(0,.77,0),Vector3(1.20,.12,.70),Color("#ad9472"),true,"wood")
	for x:float in [-.51,.51]:
		for z:float in [-.25,.25]: box_at(at+Vector3(x,.36,z),Vector3(.09,.72,.09),Color("#877358"))
	box_at(at+Vector3(0,.84,-.08),Vector3(.34,.045,.25),Color("#727f83"))
	box_at(at+Vector3(0,1.00,-.21),Vector3(.34,.28,.035),Color("#4d5a61"))

func bench(at:Vector3,sideways:bool=false) -> void:
	var size:Vector3=Vector3(.40,.11,1.3) if sideways else Vector3(1.3,.11,.4)
	box_at(at+Vector3(0,.45,0),size,Color("#ab8e6b"),false,"wood")
	box_at(at+Vector3(0,.20,0),Vector3(.24,.4,.90) if sideways else Vector3(.90,.4,.24),Color("#7e7565"))

func cart(at:Vector3,value:String,color:Color) -> void:
	box_at(at+Vector3(0,.55,0),Vector3(.85,1.10,1.6),color,true,"wood")
	box_at(at+Vector3(0,1.12,0),Vector3(1.0,.12,1.75),Color("#dfd7bd"),false,"metal")
	for x:float in [-.38,.38]:
		for z:float in [-.68,.68]: box_at(at+Vector3(x,1.53,z),Vector3(.06,.85,.06),Color("#718075"))
	box_at(at+Vector3(0,2.03,0),Vector3(1.1,.11,1.92),color,false,"metal")
	board(at+Vector3(-.55 if at.x>0 else .55,1.99,0),Vector3(.09,.37,1.75),value,color,Color("#efdfb7"),.006,-PI/2 if at.x>0 else PI/2)

func plant(at:Vector3,size:float) -> void:
	cylinder_at(at+Vector3(0,.16,0),size*.42,.32,Color("#9c7d64"))
	for j in range(5):
		var ang:float=float(j)*TAU/5.0
		sphere_at(at+Vector3(cos(ang)*size*.26,.36+size*.13,sin(ang)*size*.26),Vector3(size*.65,size*.68,size*.48),Color("#809b67"))

func tree(at:Vector3) -> void:
	cylinder_at(at+Vector3(0,1.25,0),.16,2.5,Color("#78654e"))
	for i in range(4):
		sphere_at(at+Vector3((i-1.5)*.45,2.75+i*.18,(i%2)*.4),Vector3(2,1.7,1.6),Color("#7a996a") if i%2==0 else Color("#9ab77e"))

func pole(at:Vector3) -> void:
	cylinder_at(at+Vector3(0,1.9,0),.075,3.8,Color("#65716a"))
	box_at(at+Vector3(0,3.56,0),Vector3(.42,.08,.10),Color("#53645b"))
	box_at(at+Vector3(.18,3.53,0),Vector3(.31,.10,.25),Color("#dacfa7"))

func bike(at:Vector3,color:Color,rider:bool) -> Node3D:
	var n:=Node3D.new()
	target_root.add_child(n)
	n.position=at
	for z:float in [-.57,.57]:
		var wheel:=cylinder_at(Vector3(0,.23,z),.26,.15,Color("#313735"),n)
		wheel.rotation_degrees.z=90
		var hub:=cylinder_at(Vector3(0,.23,z),.13,.17,Color("#9c9e94"),n)
		hub.rotation_degrees.z=90
	box_at(Vector3(0,.44,.12),Vector3(.43,.30,.94),color,false,"",1,n)
	box_at(Vector3(0,.67,.21),Vector3(.32,.11,.66),Color("#343e3d"),false,"",1,n)
	box_at(Vector3(0,.66,-.48),Vector3(.26,.48,.24),color,false,"",1,n)
	box_at(Vector3(0,.96,-.50),Vector3(.56,.07,.09),Color("#4e5753"),false,"",1,n)
	box_at(Vector3(0,.80,-.62),Vector3(.16,.18,.07),Color("#f0dfb3"),false,"",1,n)
	box_at(Vector3(0,.58,.63),Vector3(.15,.09,.07),Color("#b76150"),false,"",1,n)
	if rider:
		sphere_at(Vector3(0,1.07,.10),Vector3(.43,.60,.34),Color("#858e7f"),n)
		sphere_at(Vector3(0,1.49,.05),Vector3(.34,.35,.32),Color("#485751"),n)
		box_at(Vector3(0,1.44,-.10),Vector3(.26,.12,.035),Color("#384440"),false,"",1,n)
	return n

func update_traffic(delta:float,minute:int,player_at:Vector3,active:bool) -> void:
	if not active:return
	var busy:bool=(minute>=420 and minute<660) or (minute>=960 and minute<1140)
	for i in traffic.size():
		var item:Dictionary=traffic[i]
		var n:Node3D=item["node"]
		n.visible=i<4 if reduced_detail else (busy or i<5)
		var direction:float=item["direction"]
		var speed:float=item["speed"]
		var ahead:float=(player_at.z-n.position.z)*direction
		if absf(player_at.x-n.position.x)<.85 and ahead>-.25 and ahead<2.7:
			speed=.25
		# Slow for preceding visible vehicles, preserving gaps.
		for other in traffic:
			if other==item:continue
			var other_n:Node3D=other["node"]
			if other_n.visible and other["direction"]==direction:
				var gap:float=(other_n.position.z-n.position.z)*direction
				if gap>0 and gap<2.0:speed=minf(speed,1.0)
		n.position.z+=speed*direction*delta
		if n.position.z>24.8:n.position.z=-24.8
		if n.position.z< -24.8:n.position.z=24.8

	for i in walkers.size():
		var item:Dictionary=walkers[i]
		var walker:ActorVisual=item["node"]
		walker.visible=i<2 if reduced_detail else (busy or i<2)
		if not walker.visible:continue
		var direction:float=item["direction"]
		var speed:float=item["speed"]
		if player_at.distance_to(walker.position)<1.25:speed=.1
		walker.position.z+=speed*direction*delta
		if walker.position.z>24.2:walker.position.z=-24.2
		if walker.position.z< -24.2:walker.position.z=24.2
		walker.animate_walk(delta,speed)

func show_placed_book(dorm:String,active:bool) -> void:
	for id in books:books[id].visible=active and id==dorm

func build_decor(id:String,cx:float)->void:
	var entries:Dictionary={}
	for key in StudentEconomy.DECOR:
		var root:=Node3D.new()
		root.name="Decor_"+key
		target_root.add_child(root)
		entries[key]=root
		match key:
			"poster":
				box_at(Vector3(cx-5.45,1.56,2.7),Vector3(.055,.68,.49),Color("#6d796b"),false,"",1,root)
				box_at(Vector3(cx-5.41,1.63,2.7),Vector3(.018,.37,.38),Color("#d8c090"),false,"",1,root)
				box_at(Vector3(cx-5.40,1.41,2.7),Vector3(.018,.09,.38),Color("#597a75"),false,"",1,root)
			"rug":
				box_at(Vector3(cx-3.05,.08,2.75),Vector3(1.66,.045,1.2),Color("#a9604e"),false,"",1,root)
				for x in [-.65,.65]:box_at(Vector3(cx-3.05+x,.105,2.75),Vector3(.1,.01,1.08),Color("#ecd3a4"),false,"",1,root)
			"lamp":
				cylinder_at(Vector3(cx-3.8,.86,1.45),.115,.045,Color("#3c514e"),root)
				cylinder_at(Vector3(cx-3.8,1.02,1.45),.028,.32,Color("#576361"),root)
				box_at(Vector3(cx-3.8,1.2,1.5),Vector3(.25,.13,.22),Color("#d5b77e"),false,"",1,root)
			"fan":
				cylinder_at(Vector3(cx-2.9,.88,1.62),.13,.08,Color("#b0b7a9"),root)
				cylinder_at(Vector3(cx-2.9,1.03,1.62),.035,.26,Color("#6a817f"),root)
				var cage:=cylinder_at(Vector3(cx-2.9,1.23,1.62),.18,.105,Color("#7b9692"),root)
				cage.rotation.x=PI/2
				box_at(Vector3(cx-2.9,1.23,1.68),Vector3(.045,.31,.018),Color("#d3dfd2"),false,"",1,root)
				box_at(Vector3(cx-2.9,1.23,1.68),Vector3(.31,.045,.018),Color("#d3dfd2"),false,"",1,root)
			"clock":
				var clock:=cylinder_at(Vector3(cx-3.3,1.88,.11),.19,.07,Color("#d5c9ad"),root)
				clock.rotation.x=PI/2
				box_at(Vector3(cx-3.3,1.94,.158),Vector3(.025,.12,.012),Color("#4a5150"),false,"",1,root)
				box_at(Vector3(cx-3.25,1.88,.158),Vector3(.10,.025,.012),Color("#4a5150"),false,"",1,root)
		root.visible=false
	decor_nodes[id]=entries

func apply_decor(dorm:String,choices:Dictionary)->void:
	for key in decor_nodes:
		for item in decor_nodes[key]:
			decor_nodes[key][item].visible=key==dorm and bool(choices.get(item,false))


func batch_static_geometry()->void:
	# Preserve collision bodies, interactive meshes, NPCs and movable props.
	# Partition by spatial cell + shared material so distant groups can be culled.
	for zone_id in roots:
		var host:Node3D=roots[zone_id]
		var buckets:Dictionary={}
		for child in host.get_children():
			if not child is MeshInstance3D or not child.mesh is BoxMesh or child in books.values():continue
			var material:Material=child.material_override
			if material==null:continue
			var cell:=Vector2i(floori(child.position.x/8.0),floori(child.position.z/8.0))
			var key:String=str(material.get_instance_id())+":"+str(cell)
			if not buckets.has(key):buckets[key]=[]
			buckets[key].append(child)
		for group in buckets.values():
			if group.size()<3:continue
			var mm:=MultiMesh.new()
			mm.transform_format=MultiMesh.TRANSFORM_3D
			mm.mesh=BoxMesh.new()
			mm.instance_count=group.size()
			var instance:=MultiMeshInstance3D.new()
			instance.multimesh=mm
			instance.material_override=group[0].material_override
			host.add_child(instance)
			for i in group.size():
				var child:MeshInstance3D=group[i]
				# Godot BoxMesh default size is (1,1,1); use original local dimensions.
				mm.set_instance_transform(i,child.transform.scaled_local(child.mesh.size))
				host.remove_child(child)
				child.queue_free()
			static_batched+=group.size()
			static_batches+=1

func set_reduced_detail(value:bool)->void:
	reduced_detail=value
	for material in materials.values():
		material.normal_enabled=not value and material.normal_texture!=null
