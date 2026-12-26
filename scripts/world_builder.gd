extends Node3D
class_name Neighborhood

var marks:Dictionary={}
var materials:Dictionary={}
var roots:Dictionary={}
var target_root:Node3D
var traffic:Array=[]
var walkers:Array=[]
var books:Dictionary={}
var source_books:Dictionary={}
var named_buildings:Dictionary={}
var shop_signs:Dictionary={}
var vendor_row:Array[Vector3]=[]
var solid_count:int=0
var cloud_root:Node3D
const CAMPUS_CENTER:float=96.0
var decor_nodes:Dictionary={}
var static_batched:int=0
var static_batches:int=0
var reduced_detail:bool=false
const SIGN_FONT:Font=preload("res://assets/fonts/SignSans.ttf")
var zone:String="outside"
const MALE_CENTER:float=46.0
const FEMALE_CENTER:float=66.0

func build() -> void:
	for id in ["outside","male","female","campus"]:
		var root:=Node3D.new()
		root.name="Zone_"+id
		add_child(root)
		roots[id]=root
	target_root=roots["outside"]
	build_street()
	target_root=roots["male"]
	build_dorm("male",MALE_CENTER,Color("#bfccbd"))
	target_root=roots["female"]
	build_dorm("female",FEMALE_CENTER,Color("#d5c4ae"))
	target_root=roots["campus"]
	build_campus()
	batch_static_geometry()
	set_zone("outside")

func set_zone(id:String) -> void:
	zone=id
	for key in roots: roots[key].visible=(key==zone)

func spawn_at(id:String) -> Vector3:
	if id=="male": return Vector3(MALE_CENTER,0.13,3.55)
	if id=="female": return Vector3(FEMALE_CENTER,0.13,3.55)
	if id=="campus":return Vector3(CAMPUS_CENTER,.13,7.7)
	return Vector3(-4.15,0.13,13.9)

func bed_at(id:String) -> Vector3:
	var cx:float=MALE_CENTER if id=="male" else FEMALE_CENTER
	return Vector3(cx-3.55,0.13,2.65)

func exit_at(id:String) -> Vector3:
	return Vector3(-5.85,0.13,9.0 if id=="male" else -0.3)

func build_street() -> void:
	# Six-metre carriageway. Continuous pedestrian route, shop fronts set back.
	# Distances are in metres and the geography is fictional, inspired by Dramaga.
	box_at(Vector3(0,-.25,0),Vector3(47,.5,77),Color("#ccbd9f"),true,"paver",6)
	box_at(Vector3(0,.008,0),Vector3(6.2,.028,76),Color("#666768"),false,"asphalt",9)
	for side:float in [-1.0,1.0]:
		box_at(Vector3(side*4.05,.026,0),Vector3(1.90,.07,76),Color("#c7bca9"),false,"paver",12)
		box_at(Vector3(side*3.15,.05,0),Vector3(.10,.10,76),Color("#a39c8d"))
		box_at(Vector3(side*5.12,.015,0),Vector3(.20,.035,76),Color("#625e52"),false,"metal",3)
		for z in range(-34,35,5):
			box_at(Vector3(side*5.12,.044,float(z)),Vector3(.25,.045,.60),Color("#696d69"),false,"metal")
	for z:float in [-8.5,12.4,-31.0]:
		for j in range(7):box_at(Vector3(-2.6+j*.87,.033,z),Vector3(.56,.02,.78),Color("#eee4cb"))
	for z in range(-34,35,5):
		box_at(Vector3(0,.026,float(z)),Vector3(.10,.018,2.10),Color("#d0b67a"))
	# Kos Bone's terracotta porch, two wings, high ventilation, courtyard.
	house(Vector3(-10.55,0,9),Vector2(7.65,7.3),Color("#d1b99c"),"KOS BONE • PUTRA",true,2)
	house(Vector3(-10.55,0,-.3),Vector2(7.65,7.3),Color("#dec8b0"),"KOS BONE • PUTRI",true,2)
	named_buildings["kos_putra"]=Vector3(-10.55,0,9)
	named_buildings["kos_putri"]=Vector3(-10.55,0,-.3)
	marks["entry_male"]=Vector3(-6.15,0,9)
	marks["entry_female"]=Vector3(-6.15,0,-.3)
	box_at(Vector3(-5.95,.06,4.35),Vector3(2.35,.12,3.20),Color("#c8a97e"),false,"paver",2)
	for z:float in [2.9,5.8]:
		box_at(Vector3(-5.25,1.14,z),Vector3(.14,2.28,.14),Color("#4d5047"),true,"metal")
	board(Vector3(-5.25,2.48,4.35),Vector3(.12,.63,2.92),"KOS BONE",Color("#815335"),Color("#fff0cf"),.011,PI/2)
	# Short dashed walls leave full-width entrances and courtyard access.
	for z:float in [-3.1,-1.8,1.5,7.1,11.1,12.6]:
		box_at(Vector3(-5.45,.43,z),Vector3(.14,.86,1.0),Color("#b09a81"),true,"brick")
	for z:float in [-3.3,7.4,11.9]:
		box_at(Vector3(-6.35,.17,z),Vector3(.55,.34,.65),Color("#8a543a"),true,"brick")
		plant(Vector3(-6.35,.32,z),.42)
	bench(Vector3(-6.5,0,4.9),true)
	kos_noticeboard(Vector3(-7.45,0,4.15))
	# Each commercial building has its own frontage, color and merchandise.
	shop(Vector3(8.8,0,4.2),Vector2(6.4,6.0),Color("#e4ccad"),"WARTEG RATNA",Color("#916a32"),true)
	named_buildings["warteg"]=Vector3(8.8,0,4.2)
	marks["counter_warteg"]=Vector3(8.15,0,4.0)
	shop(Vector3(8.8,0,-4.2),Vector2(6.4,5.5),Color("#deceb3"),"WARUNG ABAH TOTO",Color("#795637"),false)
	named_buildings["madura"]=Vector3(8.8,0,-4.2)
	marks["counter_warung"]=Vector3(8.15,0,-4.4)
	retail(Vector3(9.0,0,14.25),Vector2(7.0,6.7),"INDOAPRIL",Color("#b32e2e"),Color("#ecc34d"),false,"grocery")
	named_buildings["indoapril"]=Vector3(9,0,14.25)
	marks["counter_indoapril"]=Vector3(10.5,0,14.25)
	marks["indoapril"]=Vector3(4.95,0,14.25)
	retail(Vector3(-10.0,0,-14.6),Vector2(7.0,6.4),"ALFAMADA",Color("#28734b"),Color("#d2bc75"),true,"grocery")
	named_buildings["alfamada"]=Vector3(-10,0,-14.6)
	marks["counter_alfamada"]=Vector3(-11.5,0,-14.6)
	marks["alfamada"]=Vector3(-5.95,0,-14.6)
	retail(Vector3(-9.7,0,-24.55),Vector2(6.5,6.4),"SELA SANDANG",Color("#87536a"),Color("#e9cbb7"),true,"fashion")
	named_buildings["clothing"]=Vector3(-9.7,0,-24.55)
	marks["counter_fashion"]=Vector3(-11.2,0,-24.55)
	marks["clothing"]=Vector3(-5.95,0,-24.55)
	shop(Vector3(8.7,0,-24.5),Vector2(6.4,5.6),Color("#d4ccb5"),"BIMO ELEKTRONIK",Color("#395c79"),false,true)
	named_buildings["electronics"]=Vector3(8.7,0,-24.5)
	marks["counter_electronics"]=Vector3(8.05,0,-24.7)
	# A continuous hawker row (the kiosks share a covered strip, not isolated carts).
	var stall_names:Array[String]=["GORENGAN IBU SOPI","KOPI UNI","BUAH TONO","BAKSO EKO"]
	var stall_styles:Array[String]=["fried","coffee","fruit","soup"]
	var stall_colors:Array[Color]=[Color("#b56c34"),Color("#54725a"),Color("#bd8e36"),Color("#8c4b33")]
	box_at(Vector3(6.12,.02,-13.25),Vector3(2.0,.04,10.0),Color("#c4b18e"),false,"paver",4)
	for i in range(4):
		var at:=Vector3(5.93,0,-9.5-float(i)*2.5)
		vendor_row.append(at)
		food_stall(at,stall_names[i],stall_colors[i],stall_styles[i])
		marks[["kiosk","coffee","fruit","bakso"][i]]=Vector3(4.88,0,at.z)
	# Connected back streets, homes, tiny workshop and laundry.
	for data in [
		[Vector3(-18.4,0,-8.4),Vector2(5.6,6.9),Color("#b69b79"),1],
		[Vector3(-18.4,0,1.0),Vector2(5.7,6.9),Color("#c4c4aa"),2],
		[Vector3(-18.4,0,11.2),Vector2(5.7,7.5),Color("#d7b38f"),1],
		[Vector3(-10.8,0,20.5),Vector2(6.8,6.6),Color("#bbb790"),1],
		[Vector3(-10.7,0,29.4),Vector2(6.5,6.1),Color("#c6ad90"),2],
		[Vector3(16.6,0,-23.0),Vector2(5.8,7.0),Color("#b9b49c"),2],
		[Vector3(16.7,0,-13.8),Vector2(5.6,6.8),Color("#d5b997"),1],
		[Vector3(16.7,0,-4.5),Vector2(5.6,6.3),Color("#adae99"),2],
		[Vector3(16.7,0,4.7),Vector2(5.6,6.4),Color("#c6b89a"),1],
		[Vector3(16.7,0,14.7),Vector2(5.6,6.8),Color("#ddc5a6"),2],
		[Vector3(9.4,0,23.0),Vector2(6.8,5.5),Color("#b4a789"),1],
		[Vector3(9.4,0,31.2),Vector2(6.8,5.6),Color("#b2b5a0"),2]]:
		house(data[0],data[1],data[2],"",data[0].x<0,int(data[3]))
	# Rear lanes have enough room to pass; barriers limit the playable slice.
	for z:float in [-38.0,38.0]:box_at(Vector3(0,.65,z),Vector3(46,1.3,.35),Color("#a59c85"),true,"plaster",8)
	for x:float in [-23.25,23.25]:box_at(Vector3(x,.65,0),Vector3(.35,1.3,76),Color("#a59c85"),true,"plaster",8)
	# Modular street furniture. Kept behind the pedestrian corridor.
	for z:float in [18.0,27.0]:
		frontage_planter(Vector3(-14.7,0,z))
	for z:float in [-18.0,-10.5]:
		frontage_planter(Vector3(-13.8,0,z))
	# Courtyard and neighborhood identity, not additional shop signs.
	courtyard_lamp(Vector3(-7.8,0,6.1))
	courtyard_lamp(Vector3(-7.8,0,2.5))
	# Painted parking bays behind the sidewalk, clear of entrances.
	for p:Vector3 in [Vector3(-6.8,0,17.0),Vector3(6.8,0,19.4)]:
		parking_mark(p)
	# Parking stays in frontage bays, not on the pavement.
	for at:Vector3 in [Vector3(-6.3,0,17.0),Vector3(6.35,0,9.3),Vector3(-6.25,0,-19.1),Vector3(6.35,0,19.4)]:
		var parked:=bike(at,Color("#394b53"),false)
		parked.rotation.y=PI/2.0
	for p:Vector3 in [Vector3(5.8,0,8.0),Vector3(-6.0,0,15.5),Vector3(5.8,0,-7.4)]:
		box_at(p+Vector3(0,.38,0),Vector3(.48,.76,.44),Color("#646d58"),true,"metal")
	for z:float in [-27,-16,-5,7,18,29]:pole(Vector3(-5.20,0,z))
	for i in range(5):
		var zz:Array=[-27,-16,-5,7,18,29]
		for offset:float in [-.16,.16]:
			var a:=Vector3(-5.20+offset,3.48,zz[i])
			var b:=Vector3(-5.20+offset,3.48,zz[i+1])
			var mid:Vector3=(a+b)*.5-Vector3(0,.42,0)
			rod(a,mid,.012,Color("#393a35"))
			rod(mid,b,.012,Color("#393a35"))
		rod(Vector3(-5.20,3.6,zz[i]),Vector3(-5.20,3.4,(zz[i]+zz[i+1])*.5),.012,Color("#373931"))
		rod(Vector3(-5.20,3.4,(zz[i]+zz[i+1])*.5),Vector3(-5.20,3.6,zz[i+1]),.012,Color("#373931"))
	for at:Vector3 in [Vector3(-19.8,0,22),Vector3(20.5,0,9.0),Vector3(-15.4,0,-20),Vector3(20.5,0,-18),Vector3(-7,0,34)]:
		tree(at)
	var colors:Array[Color]=[Color("#3b5666"),Color("#9b4532"),Color("#5a6d4e"),Color("#d2ad59"),Color("#42464b"),Color("#a95e54"),Color("#556e65"),Color("#454d63")]
	for i in range(8):
		var direction:float=1.0 if i%2==0 else -1.0
		var lane:float=-1.35 if direction<0 else 1.35
		var n:=bike(Vector3(lane,0,-31.0+i*8.6),colors[i],true)
		n.rotation.y=0.0 if direction<0 else PI
		traffic.append({"node":n,"direction":direction,"speed":3.2+(i%3)*.7,"lane":lane})
	for i in range(4):
		var walker:=ActorVisual.new()
		walker.setup(Color("#b18251") if i%2==0 else Color("#456e74"),Color("#414b4d"),Color("#c08a67"),Color("#322925"),i%2==0,"female" if i%2==1 else "male",i%3,i+3,{"outfit":"cardigan" if i%2==1 else "tee"})
		target_root.add_child(walker)
		var lane:float=-4.05 if i%2==0 else 4.05
		walker.position=Vector3(lane,0,-27.0+i*14.0)
		var direction:float=1.0 if i%2==0 else -1.0
		walker.rotation.y=PI if direction>0 else 0.0
		# Ambient walkers do not block the sidewalk.
		walkers.append({"node":walker,"direction":direction,"speed":1.05+(i%3)*.15})
	# Academic zone connection (accessible from street, not a completed university map).
	box_at(Vector3(-5.55,1.65,-34.2),Vector3(.19,3.3,.19),Color("#665746"),true,"metal")
	box_at(Vector3(-2.65,1.65,-34.2),Vector3(.19,3.3,.19),Color("#665746"),true,"metal")
	board(Vector3(-4.1,3.15,-34.2),Vector3(3.25,.54,.14),"INSTITUT BUITENZORG",Color("#815335"),Color("#f9e9c5"),.006)
	marks["campus_gate"]=Vector3(-4.10,0,-33.3)
	build_neighborhood_details()
	build_babakan_life()
	neighborhood_guide()
	build_horizon()

func retail(at:Vector3,size:Vector2,title:String,accent:Color,secondary:Color,front_east:bool,kind:String)->void:
	var facing:float=1.0 if front_east else -1.0
	at.x+=facing*.42
	var front:float=facing*size.x*.5
	# Ventilated flat roof and prominent double-color fascia. No borrowed logos.
	box_at(at+Vector3(0,.055,0),Vector3(size.x,.10,size.y),Color("#d8cbb3"),false,"tile",2.5)
	box_at(at+Vector3(-front,1.55,0),Vector3(.18,3.10,size.y),Color("#e4d7c1"),true,"plaster")
	for z:float in [-size.y*.5,size.y*.5]:box_at(at+Vector3(0,1.55,z),Vector3(size.x,3.10,.18),Color("#e4d7c1"),true,"plaster")
	box_at(at+Vector3(0,3.17,0),Vector3(size.x+.35,.18,size.y+.4),Color("#9d9a8d"),true,"metal")
	box_at(at+Vector3(front+facing*.11,2.69,0),Vector3(.24,.17,size.y+.12),secondary)
	board(at+Vector3(front+facing*.085,2.97,0),Vector3(.19,.50,size.y+.12),title,accent,Color("#fff5de"),.012,PI/2 if front_east else -PI/2)
	# One canopy, one fascia: separate vertical bands to avoid coplanar signage.
	box_at(at+Vector3(front+facing*.48,2.48,0),Vector3(1.08,.12,size.y+.20),accent,false,"metal")
	box_at(at+Vector3(front+facing*1.00,2.46,0),Vector3(.08,.16,size.y+.20),secondary,false,"metal")
	if kind=="grocery":
		# Door trim only; the main fascia carries the shop name.
		for side:float in [-1,1]:
			box_at(at+Vector3(front+facing*.22,1.16,side*.99),Vector3(.12,2.30,.13),secondary)
	# Shop windows are opaque-tinted stylised glass. Central doorway is open.
	for side:float in [-1,1]:
		var length:float=size.y*.5-.91
		var mid:float=side*(.91+length*.5)
		box_at(at+Vector3(front,1.20,mid),Vector3(.18,2.4,length),Color("#444b48"),true,"metal")
		box_at(at+Vector3(front+facing*.10,1.32,mid),Vector3(.045,1.76,length-.15),Color("#819995"))
		box_at(at+Vector3(front+facing*.13,1.30,mid+side*.10),Vector3(.04,1.65,.032),Color("#d5cbb3"))
		box_at(at+Vector3(front+facing*.14,.45,mid),Vector3(.04,.35,length-.12),accent)
		# Poster panel (original signage rather than imitation brand adverts).
		board(at+Vector3(front+facing*.15,1.15,mid),Vector3(.05,.54,.72),"SANDANG" if kind=="fashion" else "BUKA",secondary,Color("#3a392d"),.005,PI/2 if front_east else -PI/2)
	for z:float in [-.93,.93]:box_at(at+Vector3(front,1.15,z),Vector3(.25,2.3,.13),accent,true,"metal")
	box_at(at+Vector3(front,2.42,0),Vector3(.20,.24,1.88),accent,true)
	# Inset shop identity: narrow awning seams and a threshold, never a second sign.
	for k in range(9):
		var z:float=-size.y*.46+float(k)*size.y*.115
		box_at(at+Vector3(front+facing*.48,2.548,z),Vector3(.91,.012,.022),secondary,false,"metal")
	box_at(at+Vector3(front+facing*.20,.065,0),Vector3(.43,.10,1.70),Color("#a69c88"),false,"paver")
	# Window display shelves sit behind the glass, below the sightline.
	for side:float in [-1,1]:
		var mid:float=side*(size.y*.25+.45)
		box_at(at+Vector3(front+facing*.15,.64,mid),Vector3(.14,.07,.78),Color("#b2a28a"),false,"wood")
	# Interaction anchor is invisible; no duplicate sign over the fascia.
	shop_signs[title]=at+Vector3(front+facing*.48,0,size.y*.5-.5)
	shop_identity(at,size,facing,kind)
	# Display racks are positioned out of the central aisle.
	for side:float in [-1,1]:
		var rack:=at+Vector3(-facing*1.05,0,side*(size.y*.5-1.1))
		if kind=="fashion":
			box_at(rack+Vector3(0,.82,0),Vector3(.65,1.64,.12),Color("#725b47"),true,"wood")
			box_at(rack+Vector3(0,1.62,0),Vector3(.65,.08,1.32),Color("#82644c"),false,"wood")
			for k in range(5):
				var c:Array[Color]=[Color("#927753"),Color("#8b4654"),Color("#315e76"),Color("#716b54"),Color("#dbcdab")]
				box_at(rack+Vector3(0,1.23,-.51+k*.25),Vector3(.43,.56,.18),c[k])
				box_at(rack+Vector3(0,1.42,-.51+k*.25),Vector3(.50,.12,.22),c[k])
		else:
			box_at(rack+Vector3(0,.84,0),Vector3(.8,1.68,1.60),Color("#a59b86"),true,"wood")
			for y:float in [.34,.8,1.24]:
				for j in range(5):
					var colors:Array[Color]=[secondary,accent,Color("#6d8867"),Color("#c9bca6"),Color("#9b6552")]
					box_at(rack+Vector3(facing*.43,y,-.62+j*.31),Vector3(.25,.21,.19),colors[j])
	box_at(at+Vector3(-facing*size.x*.30,.62,0),Vector3(.77,1.24,1.60),Color("#b39a75"),true,"wood")
	box_at(at+Vector3(-facing*size.x*.30,1.35,0),Vector3(.93,.15,1.73),Color("#dfd0ae"),false,"tile")
	box_at(at+Vector3(-facing*size.x*.30,1.51,.4),Vector3(.28,.20,.30),Color("#514d42"))

func food_stall(at:Vector3,title:String,color:Color,style:String)->void:
	# Shared row of simple warung carts, each with category-specific stock.
	box_at(at+Vector3(0,.54,0),Vector3(1.15,1.08,2.12),color,true,"wood")
	box_at(at+Vector3(0,1.13,0),Vector3(1.28,.10,2.2),Color("#e5dbc5"),false,"metal")
	for x:float in [-.49,.49]:
		for z:float in [-.98,.98]:box_at(at+Vector3(x,1.64,z),Vector3(.065,.96,.065),Color("#625d51"),false,"metal")
	for j in range(7):box_at(at+Vector3(0,2.15,-.98+j*.32),Vector3(1.60,.10,.32),color if j%2==0 else Color("#ddd1b6"),false,"metal")
	board(at+Vector3(-.75,2.02,0),Vector3(.10,.39,2.22),title,color,Color("#fff2ce"),.008,-PI/2)
	match style:
		"fried":
			for i in range(3):
				box_at(at+Vector3(0,1.24,-.65+i*.64),Vector3(.72,.08,.51),Color("#6b7471"))
				for j in range(4):
					sphere_at(at+Vector3(-.19+j*.12,1.33,-.65+i*.64),Vector3(.19,.10,.20),Color("#d4a343") if i!=1 else Color("#bc7837"))
		"coffee":
			for j in range(5):cylinder_at(at+Vector3(-.24,1.29,-.8+j*.37),.10,.24,Color("#c9bba5"))
			cylinder_at(at+Vector3(.26,1.42,.6),.18,.5,Color("#5f6c70"))
			cylinder_at(at+Vector3(.29,1.39,-.55),.19,.44,Color("#7b604d"))
		"fruit":
			for k in range(3):
				box_at(at+Vector3(.05,1.25,-.65+k*.64),Vector3(.73,.18,.52),Color("#7d694c"),false,"wood")
				for j in range(5):sphere_at(at+Vector3(-.24+j*.12,1.42,-.65+k*.64),Vector3(.19,.18,.18),[Color("#cf8f2d"),Color("#789d4e"),Color("#be4330")][k])
		"soup":
			cylinder_at(at+Vector3(.15,1.43,-.62),.28,.48,Color("#9caaa5"))
			cylinder_at(at+Vector3(.15,1.69,-.62),.30,.06,Color("#c9d0c9"))
			for i in range(3):
				cylinder_at(at+Vector3(-.12,1.28,.05+i*.32),.14,.15,Color("#e9ddc4"))
				sphere_at(at+Vector3(-.12,1.37,.05+i*.32),Vector3(.14,.10,.14),Color("#b28c64"))

func build_horizon()->void:
	# Distant low-poly silhouettes hide the empty world horizon; no collision.
	for side:float in [-1,1]:
		for i in range(7):
			var z:float=-58.0+float(i)*19
			sphere_at(Vector3(side*(39.0+float(i%3)*6),3.3+float(i%3)*1.25,z),Vector3(24,11+float(i%3)*4,26),Color("#768d7a"))
			box_at(Vector3(side*30.5,2.8+float(i%2),z*.79),Vector3(6.5,5.6+float(i%2)*2,7.9),Color("#acaa94"),false,"plaster")
	for z:float in [-70,70]:
		for x in range(-40,41,13):
			sphere_at(Vector3(float(x),2.9,z),Vector3(24,12,21),Color("#92a696"))
	# Sky is rendered by DayAtmosphere; avoid floating low-poly cloud blobs.

func build_campus()->void:
	var cx:float=CAMPUS_CENTER
	box_at(Vector3(cx,-.24,0),Vector3(26,.48,28),Color("#c8bfa5"),true,"paver",4)
	box_at(Vector3(cx,.05,1),Vector3(7.2,.1,20),Color("#d5c9b0"),false,"tile",5)
	for side:float in [-1,1]:
		box_at(Vector3(cx+side*11.8,.65,0),Vector3(.25,1.3,28),Color("#9d9b82"),true,"brick")
		box_at(Vector3(cx+side*7,0.2,2.7),Vector3(4.5,.4,6.4),Color("#7f825a"),true,"brick")
		for z:float in [0,4]:tree(Vector3(cx+side*7,.25,z))
		bench(Vector3(cx+side*4,0,4.7),true)
	# Academic hall has a readable, original identity and solid structure.
	box_at(Vector3(cx,2.3,-8.8),Vector3(22,4.6,5.5),Color("#dbccad"),true,"plaster",4)
	box_at(Vector3(cx,4.72,-8.8),Vector3(22.5,.24,5.9),Color("#78604c"),false,"roof")
	for x in range(-9,10,3):
		box_at(Vector3(cx+float(x),1.9,-5.98),Vector3(1.55,2.2,.13),Color("#526b67"))
		box_at(Vector3(cx+float(x),1.9,-5.87),Vector3(.09,2.3,.08),Color("#e8d7bd"))
	for x:float in [-9,-5,-1,3,7]:
		box_at(Vector3(cx+x,1.45,-4.85),Vector3(.34,2.90,.34),Color("#b19b80"),true,"plaster")
	box_at(Vector3(cx,3.03,-4.85),Vector3(21,.20,2.6),Color("#a78f72"),false,"wood")
	board(Vector3(cx,3.92,-5.89),Vector3(8.5,.72,.20),"INSTITUT BUITENZORG • PKU",Color("#795039"),Color("#ffeed0"),.013)
	marks["campus_exit"]=Vector3(cx,0,11.7)
	marks["academic_board"]=Vector3(cx-3.0,0,-3.2)
	board(Vector3(cx-3.0,1.95,-4.1),Vector3(2.25,.95,.16),"PENGUMUMAN MAHASISWA",Color("#596b54"),Color("#f0e6ca"),.005)
	box_at(Vector3(cx,.65,13.8),Vector3(26,1.3,.25),Color("#9d9b82"),true,"brick")
	box_at(Vector3(cx,.65,-13.8),Vector3(26,1.3,.25),Color("#9d9b82"),true,"brick")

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
	# Wall-mounted room identity kits; high above furniture and outside door swings.
	for z:float in [-2.7,2.7]:
		room_wall_kit(Vector3(cx-5.48,0,z),true,id=="female")
	room_wall_kit(Vector3(cx+5.48,0,2.65),false,id=="female")
	# Player room at west/south; other rooms and common areas furnished.
	for z:float in [-2.7,2.7]:
		bed(Vector3(cx-4.72,0,z+0.45),Color("#758f8b") if id=="male" else Color("#b78c86"))
		desk(Vector3(cx-3.3,0,z-1.1))
		box_at(Vector3(cx-4.85,.80,z-1.15),Vector3(.80,1.6,.70),Color("#bd9b78"),true,"wood")
		# Wardrobe panels and pulls face into the room.
		for dz:float in [-.17,.17]:
			box_at(Vector3(cx-4.44,.86,z-1.15+dz),Vector3(.035,1.38,.30),Color("#a98969"),false,"wood")
			box_at(Vector3(cx-4.40,.91,z-1.15+dz*.28),Vector3(.055,.17,.035),Color("#d8c79f"))
	bed(Vector3(cx+4.65,0,-2.5),Color("#8493a3"))
	desk(Vector3(cx+3.05,0,-3.6))
	# Shared lounge and laundry corner.
	box_at(Vector3(cx+4.05,.37,3.6),Vector3(2.25,.74,.75),Color("#a39a83"),true,"wood")
	box_at(Vector3(cx+4.05,.88,3.89),Vector3(2.25,.55,.18),Color("#817f70"),true,"wood")
	box_at(Vector3(cx+3.3,.36,2.0),Vector3(1.2,.72,.72),Color("#bba37d"),true,"wood")
	for x:float in [2.7,4.3]:
		box_at(Vector3(cx+x,.22,1.2),Vector3(.42,.44,.42),Color("#7b8d83"),true,"wood")
	box_at(Vector3(cx+4.96,.55,1.25),Vector3(.68,1.1,.65),Color("#c4c9c6"),true,"metal")
	# Bedding, rug, suitcase, personal desk details.
	box_at(Vector3(cx-3.15,.055,2.75),Vector3(1.7,.035,1.2),Color("#a7a68c"),false,"wood")
	box_at(Vector3(cx-2.8,.20,3.65),Vector3(.70,.40,.35),Color("#9e7754"),true,"wood")
	box_at(Vector3(cx-2.8,.42,3.65),Vector3(.28,.04,.08),Color("#3b4b4a"))
	board(Vector3(cx,2.35,4.82),Vector3(1.85,.36,.08),"GEDUNG PUTRA" if id=="male" else "GEDUNG PUTRI",Color("#3e6158"),Color("#f3e6ca"),.005,PI)
	# The room and hallway labels are functional waypoint cues.
	board(Vector3(cx-1.2,2.34,2.55),Vector3(.08,.30,1.22),"KAMAR KAMU",Color("#4a6156"),Color("#f4e7c6"),.0045,PI/2)
	board(Vector3(cx+1.20,2.34,2.55),Vector3(.08,.30,1.38),"RUANG BERSAMA",Color("#4a6156"),Color("#f4e7c6"),.0045,-PI/2)
	marks["exit_"+id]=Vector3(cx,0,4.35)
	marks["suitcase_"+id]=Vector3(cx-2.8,0,3.05)
	marks["bed_"+id]=Vector3(cx-4.3,0,2.95)
	marks["desk_"+id]=Vector3(cx-3.3,0,2.25)
	books[id]=notebook(Vector3(cx-3.68,.86,1.77))
	books[id].visible=false
	source_books[id]=notebook(Vector3(cx-2.8,.46,3.65))
	source_books[id].visible=true
	marks["lounge_"+id]=Vector3(cx+3.25,0,2.5)
	marks["decor_"+id]=Vector3(cx-2.15,0,2.6)
	build_decor(id,cx)
	dorm_life(id,cx)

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
	if solid:add_box_collider(parent_node,at,size)
	return m

func add_box_collider(host:Node3D,at:Vector3,size:Vector3,layer:int=1)->AnimatableBody3D:
	var body:=AnimatableBody3D.new()
	body.name="MovingPedestrianCollider"
	body.collision_layer=layer
	body.collision_mask=0
	body.sync_to_physics=true
	var coll:=CollisionShape3D.new()
	var shape:=BoxShape3D.new();shape.size=size
	coll.shape=shape;body.add_child(coll);host.add_child(body);body.position=at
	solid_count+=1
	return body

func notebook(at:Vector3)->Node3D:
	var root:=Node3D.new();root.name="Notebook";target_root.add_child(root);root.position=at
	box_at(Vector3.ZERO,Vector3(.24,.035,.30),Color("#9d472b"),false,"",1,root)
	box_at(Vector3(.005,-.017,0),Vector3(.226,.030,.282),Color("#eee0bb"),false,"",1,root)
	box_at(Vector3(0,.019,-.06),Vector3(.125,.003,.07),Color("#f3e5c6"),false,"",1,root)
	return root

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
		var roof:=box_at(at+Vector3(side*size.x*.255,h+.42,0),Vector3(size.x*.57,.18,size.y+.45),Color("#965437") if value.begins_with("KOS") else Color("#ad7954"),false,"roof",3.0)
		roof.rotation_degrees.z=-side*16.0
	if value.begins_with("KOS"):
		# Brick plinth, balcony rails, sun shading and decorative stonework.
		box_at(at+Vector3(front+signf(front)*.075,.35,0),Vector3(.15,.70,size.y),Color("#ad7a56"),false,"brick",3)
		for j in range(6):
			box_at(at+Vector3(front+signf(front)*.35,3.45,-size.y*.43+float(j)*size.y*.17),Vector3(.09,1.16,.10),Color("#6d5140"),false,"wood")
		box_at(at+Vector3(front+signf(front)*.32,4.10,0),Vector3(.34,.12,size.y),Color("#6d5140"),false,"wood")
		box_at(at+Vector3(front+signf(front)*.4,2.45,0),Vector3(.94,.14,2.1),Color("#975c3b"),false,"metal")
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
	shop_identity(at,size,-1.0,"warteg" if food else ("electronics" if electronics else "warung"))
	if electronics:
		# Compact display table with lamp, electronics boxes and a wall clock.
		box_at(at+Vector3(.9,.63,1.4),Vector3(1.4,1.25,.68),Color("#89939a"),true,"metal")
		for i in range(3):
			box_at(at+Vector3(.9+float(i-1)*.44,1.4,1.4),Vector3(.34,.26,.27),Color("#c5c9c5") if i%2==0 else Color("#758b99"))
	if food:
		for z:float in [1.55,-1.90]:
			desk(at+Vector3(1.15,0,z))
			for side:float in [-1,1]:
				box_at(at+Vector3(1.15+side*.6,.22,z),Vector3(.43,.44,.43),Color("#70877c"),true,"wood")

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
	# Folded blanket hem, pillow seam, and framed headboard.
	box_at(at+Vector3(0,.67,-.96),Vector3(.98,.85,.09),Color("#b19a77"),false,"wood")
	box_at(at+Vector3(0,.665,-.30),Vector3(.92,.025,.16),color.lightened(.16))
	box_at(at+Vector3(0,.75,-.64),Vector3(.63,.025,.31),Color("#eee6d6"))
	for x:float in [-.44,.44]:
		box_at(at+Vector3(x,.65,-.90),Vector3(.055,.82,.055),Color("#806b53"),false,"wood")

func desk(at:Vector3) -> void:
	box_at(at+Vector3(0,.77,0),Vector3(1.20,.12,.70),Color("#ad9472"),true,"wood")
	for x:float in [-.51,.51]:
		for z:float in [-.25,.25]: box_at(at+Vector3(x,.36,z),Vector3(.09,.72,.09),Color("#877358"))
	box_at(at+Vector3(0,.84,-.08),Vector3(.34,.045,.25),Color("#727f83"))
	box_at(at+Vector3(0,1.00,-.21),Vector3(.34,.28,.035),Color("#4d5a61"))
	# Keyboard, notebook and pencil cup are small non-blocking props.
	box_at(at+Vector3(0,.866,-.07),Vector3(.27,.012,.12),Color("#454f52"))
	box_at(at+Vector3(.40,.845,.10),Vector3(.22,.035,.29),Color("#d9c9a5"))
	cylinder_at(at+Vector3(-.43,.93,-.15),.075,.19,Color("#7b8b79"))
	for x:float in [-.46,-.42,-.39]:
		box_at(at+Vector3(x,1.07,-.15),Vector3(.014,.19,.014),Color("#a86c44"))

func bench(at:Vector3,sideways:bool=false) -> void:
	var size:Vector3=Vector3(.40,.11,1.3) if sideways else Vector3(1.3,.11,.4)
	box_at(at+Vector3(0,.45,0),size,Color("#a77b4e"),true,"wood")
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
	cylinder_at(at+Vector3(0,1.25,0),.16,2.5,Color("#76543b"))
	add_box_collider(target_root,at+Vector3(0,1.25,0),Vector3(.34,2.5,.34))
	for i in range(4):
		sphere_at(at+Vector3((i-1.5)*.45,2.75+i*.18,(i%2)*.4),Vector3(2,1.7,1.6),Color("#7a996a") if i%2==0 else Color("#9ab77e"))

func pole(at:Vector3) -> void:
	cylinder_at(at+Vector3(0,1.9,0),.075,3.8,Color("#65716a"))
	add_box_collider(target_root,at+Vector3(0,1.9,0),Vector3(.16,3.8,.16))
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
	add_box_collider(n,Vector3(0,.49,0),Vector3(.65,.98,1.55),4 if rider else 1)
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
		for child in n.get_children():
			if child is StaticBody3D:child.collision_layer=4 if n.visible else 0
		var direction:float=item["direction"]
		var speed:float=item["speed"]
		var ahead:float=(player_at.z-n.position.z)*direction
		if absf(player_at.x-n.position.x)<.85 and ahead>-.25 and ahead<2.7:
			speed=0.0
		# Slow for preceding visible vehicles, preserving gaps.
		for other in traffic:
			if other==item:continue
			var other_n:Node3D=other["node"]
			if other_n.visible and other["direction"]==direction:
				var gap:float=(other_n.position.z-n.position.z)*direction
				if gap>0 and gap<2.0:speed=minf(speed,1.0)
		n.position.z+=speed*direction*delta
		if n.position.z>36.5:n.position.z=-36.5
		if n.position.z< -36.5:n.position.z=36.5

	for i in walkers.size():
		var item:Dictionary=walkers[i]
		var walker:ActorVisual=item["node"]
		walker.visible=i<2 if reduced_detail else (busy or i<2)
		
		if not walker.visible:continue
		var direction:float=item["direction"]
		var speed:float=item["speed"]
		if player_at.distance_to(walker.position)<1.0:speed=0.0
		walker.position.z+=speed*direction*delta
		if walker.position.z>36.2:walker.position.z=-36.2
		if walker.position.z< -36.2:walker.position.z=36.2
		walker.animate_walk(delta,speed)

func show_placed_book(dorm:String,active:bool) -> void:
	for id in books:books[id].visible=active and id==dorm

func show_source_book(dorm:String,active:bool)->void:
	for id in source_books:source_books[id].visible=active and id==dorm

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
	# Batch static box, sphere and cylinder primitives by material and spatial cell.
	# Collision bodies, signs, interactive roots and moving actors remain independent.
	for zone_id in roots:
		var host:Node3D=roots[zone_id]
		var buckets:Dictionary={}
		for child in host.get_children():
			if not child is MeshInstance3D or child in books.values():continue
			var material:Material=child.material_override
			if material==null:continue
			var kind:String=""
			if child.mesh is BoxMesh:kind="box"
			elif child.mesh is SphereMesh:kind="sphere"
			elif child.mesh is CylinderMesh:kind="cylinder"
			else:continue
			var cell:=Vector2i(floori(child.position.x/8.0),floori(child.position.z/8.0))
			var key:String=kind+":"+str(material.get_instance_id())+":"+str(cell)
			if not buckets.has(key):buckets[key]=[]
			buckets[key].append(child)
		for key in buckets:
			var group:Array=buckets[key]
			if group.size()<3:continue
			var kind:String=key.split(":")[0]
			var mm:=MultiMesh.new()
			mm.transform_format=MultiMesh.TRANSFORM_3D
			match kind:
				"box":mm.mesh=BoxMesh.new()
				"sphere":
					var sphere:=SphereMesh.new();sphere.radius=.5;sphere.height=1.0;sphere.radial_segments=9;sphere.rings=5
					mm.mesh=sphere
				"cylinder":
					var cylinder:=CylinderMesh.new();cylinder.top_radius=.5;cylinder.bottom_radius=.5;cylinder.height=1.0;cylinder.radial_segments=10
					mm.mesh=cylinder
			mm.instance_count=group.size()
			var instance:=MultiMeshInstance3D.new()
			instance.multimesh=mm
			instance.material_override=group[0].material_override
			instance.visibility_range_end=52.0
			instance.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			host.add_child(instance)
			for i in group.size():
				var child:MeshInstance3D=group[i]
				var transform:Transform3D=child.transform
				if kind=="box":transform=transform.scaled_local(child.mesh.size)
				elif kind=="cylinder":
					var source:CylinderMesh=child.mesh
					transform=transform.scaled_local(Vector3(source.top_radius*2.0,source.height,source.bottom_radius*2.0))
				mm.set_instance_transform(i,transform)
				host.remove_child(child)
				child.queue_free()
			static_batched+=group.size()
			static_batches+=1

func set_reduced_detail(value:bool)->void:
	reduced_detail=value
	for material in materials.values():
		material.normal_enabled=not value and material.normal_texture!=null

# Reusable neighborhood prop: freestanding noticeboard facing the street (+X).
# Footprint is deliberately inside the courtyard, away from the sidewalk.
func kos_noticeboard(at:Vector3)->void:
	var timber:=Color("#77513b")
	var edge:=Color("#a77c51")
	var paper:=Color("#e9d8ad")
	for z:float in [-.62,.62]:
		box_at(at+Vector3(0,.90,z),Vector3(.11,1.80,.11),timber,true,"wood")
		box_at(at+Vector3(0,.08,z),Vector3(.34,.16,.30),Color("#81786a"),true,"paver")
	box_at(at+Vector3(0,1.40,0),Vector3(.13,.82,1.48),timber,true,"wood")
	box_at(at+Vector3(.075,1.40,0),Vector3(.025,.69,1.32),Color("#b69264"),false,"wood")
	# Pinned notices occupy separate panels; no coplanar surfaces.
	for z:float in [-.39,0,.39]:
		box_at(at+Vector3(.096,1.39,z),Vector3(.018,.42,.29),paper)
		for line:int in range(3):
			box_at(at+Vector3(.108,1.46-float(line)*.075,z),Vector3(.008,.012,.19),Color("#8c765a"))
	box_at(at+Vector3(0,1.86,0),Vector3(.36,.10,1.64),edge,false,"wood")

# Reusable modular street furniture. Dimensions in metres; no interaction anchors.
func frontage_planter(at:Vector3)->void:
	var clay:=Color("#a16a4c")
	var rim:=Color("#c18b66")
	box_at(at+Vector3(0,.20,0),Vector3(.70,.40,1.32),clay,true,"brick")
	box_at(at+Vector3(0,.41,0),Vector3(.78,.10,1.40),rim,false,"paver")
	box_at(at+Vector3(0,.47,0),Vector3(.58,.025,1.17),Color("#554737"))
	for i:int in range(3):
		var p:=at+Vector3(0,.58,-.38+float(i)*.38)
		plant(p,.34)

func courtyard_lamp(at:Vector3)->void:
	var iron:=Color("#51594e")
	box_at(at+Vector3(0,.08,0),Vector3(.30,.16,.30),Color("#8b8371"),true,"paver")
	box_at(at+Vector3(0,1.03,0),Vector3(.075,1.94,.075),iron,true,"metal")
	box_at(at+Vector3(0,2.03,0),Vector3(.28,.26,.28),Color("#e6c995"))
	box_at(at+Vector3(0,2.19,0),Vector3(.38,.08,.38),iron,false,"metal")
	for x:float in [-.13,.13]:
		for z:float in [-.13,.13]:
			box_at(at+Vector3(x,2.03,z),Vector3(.025,.28,.025),iron)

func parking_mark(at:Vector3)->void:
	# Flush paint, not collision geometry.
	for z:float in [-.75,.75]:
		box_at(at+Vector3(0,.018,z),Vector3(.85,.012,.045),Color("#e0d3b5"))

# Reusable wall-mounted room kit. The wall is at x=at.x; inward points into room.
func room_wall_kit(at:Vector3,inward_east:bool,rose:bool)->void:
	var facing:float=1.0 if inward_east else -1.0
	var timber:=Color("#99795a")
	var paper:=Color("#e9ddc0")
	var accent:=Color("#a77972") if rose else Color("#6b8984")
	# Shelf above head height; bracket and books have separate depth layers.
	box_at(at+Vector3(facing*.15,2.14,0),Vector3(.34,.065,1.35),timber,false,"wood")
	for z:float in [-.48,.48]:
		box_at(at+Vector3(facing*.09,2.04,z),Vector3(.18,.17,.045),Color("#6e6253"))
	for i:int in range(5):
		var z:float=-.43+float(i)*.12
		var height:float=.19+float(i%3)*.035
		box_at(at+Vector3(facing*.16,2.175+height*.5,z),Vector3(.20,height,.085),[accent,Color("#b18b54"),Color("#777b86")][i%3])
	# Framed print with abstract botanical motif; no text or floating labels.
	box_at(at+Vector3(facing*.035,1.55,0),Vector3(.07,.62,.76),timber)
	box_at(at+Vector3(facing*.078,1.55,0),Vector3(.018,.51,.65),paper)
	box_at(at+Vector3(facing*.091,1.51,0),Vector3(.012,.29,.025),accent)
	for z:float in [-.12,.12]:
		box_at(at+Vector3(facing*.095,1.60,z),Vector3(.012,.12,.13),accent)

# Street-scale details: separate from interaction anchors and pedestrian lanes.
func build_neighborhood_details()->void:
	# Painted house numbers and ventilation grilles on the rear residential row.
	for z:float in [-8.4,1.0,11.2]:
		vent_panel(Vector3(-15.48,0,z),1.0)
	for z:float in [-23.0,-13.8,-4.5,4.7,14.7]:
		vent_panel(Vector3(13.68,0,z),-1.0)
	# Sidewalk seating and small planters stay in the frontage recess.
	# No objects are placed in the 1.9 m pedestrian corridor.
	for z:float in [-28.1,-20.6]:
		frontage_planter(Vector3(-6.7,0,z))
	for z:float in [11.0,17.8]:
		frontage_planter(Vector3(6.5,0,z))
	# Drain covers and painted utility markings lie flush with the road.
	for z:float in [-25,-12,2,22]:
		box_at(Vector3(2.78,.035,z),Vector3(.36,.025,.52),Color("#555852"),false,"metal")
		for k in range(4):
			box_at(Vector3(2.78,.051,z-.17+float(k)*.11),Vector3(.25,.008,.025),Color("#343936"))
	# Street-side low retaining planters frame the boarding courtyard.
	for z:float in [3.25,5.45]:
		box_at(Vector3(-8.5,.23,z),Vector3(.65,.46,.62),Color("#aa7454"),true,"brick")
		plant(Vector3(-8.5,.46,z),.34)

func vent_panel(at:Vector3,facing:float)->void:
	# High wall vents are decorative and do not obstruct doors.
	box_at(at+Vector3(facing*.035,2.18,0),Vector3(.07,.48,.95),Color("#77796e"),false,"metal")
	for k in range(4):
		box_at(at+Vector3(facing*.08,2.02+float(k)*.105,0),Vector3(.06,.035,.82),Color("#a4a397"))

# Babakan district dressing: domestic frontage, utilities and lived-in service areas.
# All props use the same static batching pipeline as the buildings.
func build_babakan_life()->void:
	# Residential row: varied window shades, awnings, meters and laundry.
	# Coordinates are facade planes, facing the street; no props on the sidewalk.
	var homes:Array=[
		[Vector3(-15.55,0,-8.4),1.0,1],
		[Vector3(-15.55,0,1.0),1.0,2],
		[Vector3(-15.55,0,11.2),1.0,1],
		[Vector3(13.67,0,-23.0),-1.0,2],
		[Vector3(13.67,0,-13.8),-1.0,1],
		[Vector3(13.67,0,-4.5),-1.0,2],
		[Vector3(13.67,0,4.7),-1.0,1],
		[Vector3(13.67,0,14.7),-1.0,2]]
	for i:int in range(homes.size()):
		var h:Array=homes[i]
		residential_front(h[0],float(h[1]),int(h[2]),i)
	# The kos has a shared social courtyard, distinct from the commercial street.
	for z:float in [7.0,10.9,-2.0,1.3]:
		kos_balcony_detail(Vector3(-6.72,0,z),z>4.0)
	# Water and waste service points behind the frontage, not in walking lanes.
	for p:Vector3 in [Vector3(-20.7,0,-5.0),Vector3(20.4,0,1.0),Vector3(-19.8,0,17.0)]:
		service_corner(p)
	# Shop awning support brackets and exterior signs, not extra interaction anchors.
	for p:Vector3 in [Vector3(5.4,0,4.2),Vector3(5.4,0,-4.2),Vector3(5.5,0,-24.5)]:
		shop_brackets(p,-1.0,2.35)
	for p:Vector3 in [Vector3(-6.0,0,-14.6),Vector3(-6.0,0,-24.55)]:
		shop_brackets(p,1.0,2.45)
	# Small neighborhood fixtures: direction signs, water tap and rubbish sorting.
	direction_post(Vector3(-5.85,0,-29.4))
	water_station(Vector3(-8.15,0,3.1))
	marks["water_station"]=Vector3(-7.65,0,3.1)
	marks["courtyard_rest"]=Vector3(-6.05,0,4.9)
	waste_station(Vector3(6.35,0,7.9))
	# Raised roof tanks and gutters are attached to homes, never floating.
	for p:Vector3 in [Vector3(-18.4,0,1),Vector3(16.7,0,-4.5),Vector3(16.7,0,14.7)]:
		roof_service(p,5.3)
	for p:Vector3 in [Vector3(-10.55,0,9),Vector3(-10.55,0,-.3)]:
		kos_roof_service(p)

func residential_front(at:Vector3,facing:float,levels:int,variant:int)->void:
	var wood:=Color("#77583f")
	var iron:=Color("#535a54")
	var shade:Array[Color]=[Color("#a86b48"),Color("#637e70"),Color("#a68b5b"),Color("#7d8172")]
	var cloth:Array[Color]=[Color("#e1d2ad"),Color("#718a9c"),Color("#ad6b57"),Color("#8d9472")]
	var c:Color=shade[variant%shade.size()]
	# Sheet-metal rain hood over the entrance, with diagonal supports.
	var hood:=box_at(at+Vector3(facing*.43,2.20,0),Vector3(.92,.08,1.58),c,false,"metal")
	hood.rotation_degrees.z=-facing*8
	for z:float in [-.61,.61]:
		rod(at+Vector3(facing*.08,1.78,z),at+Vector3(facing*.78,2.15,z),.025,iron)
	# Electric meter, conduit and number plate on the wall.
	box_at(at+Vector3(facing*.10,1.45,1.02),Vector3(.20,.32,.26),Color("#b6b3a2"),false,"metal")
	box_at(at+Vector3(facing*.21,1.49,1.02),Vector3(.035,.12,.16),Color("#576862"))
	rod(at+Vector3(facing*.08,1.63,1.02),at+Vector3(facing*.08,2.55,1.02),.018,iron)
	box_at(at+Vector3(facing*.10,1.75,-.91),Vector3(.09,.21,.28),wood)
	# Window sills and louvred shutters.
	for f:int in range(levels):
		for z:float in [-2.15,2.15]:
			var y:float=1.25+float(f)*2.65
			box_at(at+Vector3(facing*.13,y-.55,z),Vector3(.28,.09,1.28),Color("#b4a58e"),false,"paver")
			for k:int in range(3):
				box_at(at+Vector3(facing*.16,y-.23+float(k)*.22,z),Vector3(.035,.026,.83),Color("#a2ada0"))
	# One clothesline per selected home, with folded cloth silhouettes.
	if variant%2==0:
		var y:float=2.45 if levels==1 else 4.95
		for z:float in [-1.25,1.25]:
			rod(at+Vector3(0,y,z),at+Vector3(facing*.63,y,z),.025,iron)
		rod(at+Vector3(facing*.62,y,-1.25),at+Vector3(facing*.62,y,1.25),.012,iron)
		for k:int in range(4):
			var z:float=-.91+float(k)*.57
			box_at(at+Vector3(facing*.62,y-.26,z),Vector3(.045,.48,.43),cloth[(k+variant)%4])

func kos_balcony_detail(at:Vector3,putra:bool)->void:
	# Balcony rail infill, flower pots and a towel over the rail.
	var rail:=Color("#75543e")
	for i:int in range(5):
		box_at(at+Vector3(.04,3.55,-.40+float(i)*.20),Vector3(.045,.72,.035),rail)
	box_at(at+Vector3(.04,3.92,0),Vector3(.07,.06,1.0),rail)
	box_at(at+Vector3(.08,3.74,.22),Vector3(.07,.36,.30),Color("#879d9a") if putra else Color("#b88882"))
	box_at(at+Vector3(.12,.22,0),Vector3(.34,.42,.42),Color("#9b6144"),false,"brick")
	plant(at+Vector3(.12,.43,0),.28)

func shop_brackets(at:Vector3,facing:float,height:float)->void:
	var iron:=Color("#55574c")
	for z:float in [-1.8,1.8]:
		rod(at+Vector3(0,height-.55,z),at+Vector3(facing*.64,height,z),.035,iron)
		rod(at+Vector3(0,height,z),at+Vector3(facing*.64,height,z),.025,iron)

func service_corner(at:Vector3)->void:
	var metal:=Color("#6e7971")
	box_at(at+Vector3(0,.08,0),Vector3(1.25,.16,1.25),Color("#a29a87"),true,"paver")
	cylinder_at(at+Vector3(0,.62,0),.39,.92,metal)
	cylinder_at(at+Vector3(0,1.10,0),.41,.08,Color("#59635e"))
	rod(at+Vector3(.43,.18,0),at+Vector3(.43,.93,0),.035,metal)

func direction_post(at:Vector3)->void:
	var wood:=Color("#70533e")
	box_at(at+Vector3(0,1.05,0),Vector3(.12,2.1,.12),wood,true,"wood")
	board(at+Vector3(.03,1.75,0),Vector3(.13,.36,1.3),"KOS BONE",Color("#79563e"),Color("#f0dfbd"),.006,PI/2)
	board(at+Vector3(.03,1.32,0),Vector3(.13,.34,1.3),"KAMPUS",Color("#587063"),Color("#f0dfbd"),.006,PI/2)

func water_station(at:Vector3)->void:
	box_at(at+Vector3(0,.35,0),Vector3(.55,.70,.58),Color("#a39d88"),true,"paver")
	box_at(at+Vector3(0,.73,0),Vector3(.62,.08,.65),Color("#c3b9a1"))
	rod(at+Vector3(0,.76,0),at+Vector3(0,1.06,0),.035,Color("#78837b"))
	rod(at+Vector3(0,1.06,0),at+Vector3(.18,1.06,0),.035,Color("#78837b"))

func waste_station(at:Vector3)->void:
	for i:int in range(2):
		var p:=at+Vector3(0,0,float(i)*.52)
		var c:=Color("#637c65") if i==0 else Color("#81765f")
		box_at(p+Vector3(0,.36,0),Vector3(.42,.72,.43),c,true,"metal")
		box_at(p+Vector3(0,.74,0),Vector3(.46,.08,.47),Color("#4e5b51"))

func roof_service(at:Vector3,height:float)->void:
	# Water tank on a short platform behind the ridge.
	var p:=at+Vector3(0,height+.58,0)
	box_at(p,Vector3(1.05,.14,1.05),Color("#77796e"),false,"metal")
	cylinder_at(p+Vector3(0,.42,0),.42,.74,Color("#527b83"))
	cylinder_at(p+Vector3(0,.81,0),.43,.08,Color("#42636b"))

func kos_roof_service(at:Vector3)->void:
	# Gutters follow both eaves; downpipes terminate at ground level.
	var c:=Color("#766b5a")
	for side:float in [-1,1]:
		var x:float=side*3.95
		rod(at+Vector3(x,5.25,-3.65),at+Vector3(x,5.25,3.65),.055,c)
		rod(at+Vector3(x,5.25,3.5),at+Vector3(x,.15,3.5),.045,c)

# Interior dressing uses non-blocking detail meshes attached to existing furniture.
# All floor-level furniture is already collidable; the central aisle stays clear.
func shop_identity(at:Vector3,size:Vector2,facing:float,kind:String)->void:
	var back:float=-facing*(size.x*.5-.16)
	var ink:=Color("#404a45")
	var paper:=Color("#eee1c2")
	var wood:=Color("#96734e")
	# Ceiling light strips and electrical conduit.
	for z:float in [-size.y*.28,size.y*.28]:
		box_at(at+Vector3(0,2.38,z),Vector3(1.15,.06,.18),Color("#eee8d4"))
		box_at(at+Vector3(0,2.42,z),Vector3(1.28,.06,.23),ink)
	if kind=="fashion":
		# Full-length mirror and fitting-room curtain on the rear wall.
		box_at(at+Vector3(back,1.23,0),Vector3(.08,2.05,1.05),wood,false,"wood")
		box_at(at+Vector3(back+facing*.05,1.23,0),Vector3(.025,1.88,.89),Color("#9aafaa"))
		for z:float in [-.58,.58]:
			box_at(at+Vector3(back+facing*.06,1.23,z),Vector3(.07,2.05,.05),wood)
		for i:int in range(6):
			box_at(at+Vector3(back+facing*.08,1.32,1.15+float(i)*.12),Vector3(.08,1.55,.13),Color("#ad7c84") if i%2==0 else Color("#966d78"))
	elif kind=="grocery" or kind=="warung":
		# Rear-wall shelves, packaged staples and handwritten price strips.
		for y:float in [.70,1.25,1.80]:
			box_at(at+Vector3(back+facing*.16,y,0),Vector3(.35,.07,2.4),wood,false,"wood")
			for j:int in range(8):
				var colors:Array[Color]=[Color("#c49a55"),Color("#82966d"),Color("#b46d52"),Color("#d9cba4")]
				box_at(at+Vector3(back+facing*.20,y+.17,-1.03+float(j)*.29),Vector3(.20,.27,.19),colors[j%4])
		board(at+Vector3(back+facing*.08,2.12,0),Vector3(.06,.26,1.75),"SEMBAKO",ink,paper,.004,PI/2 if facing>0 else -PI/2)
	elif kind=="warteg":
		# Tiled splashback, menu board, steel pots and utensil rack.
		box_at(at+Vector3(back,1.0,0),Vector3(.06,1.35,size.y-.35),Color("#c3c5ad"),false,"tile",2)
		board(at+Vector3(back+facing*.06,1.98,0),Vector3(.07,.50,2.0),"MENU HARI INI",ink,paper,.005,PI/2 if facing>0 else -PI/2)
		for z:float in [-1.5,0,1.5]:
			var p:=at+Vector3(back+facing*.40,.92,z)
			cylinder_at(p,.23,.30,Color("#818b86"))
			cylinder_at(p+Vector3(0,.17,0),.25,.045,Color("#a9b0a4"))
			cylinder_at(p+Vector3(0,.21,0),.06,.05,ink)
	elif kind=="electronics":
		for z:float in [-1.4,0,1.4]:
			box_at(at+Vector3(back+facing*.09,1.60,z),Vector3(.12,.73,1.05),ink)
			box_at(at+Vector3(back+facing*.16,1.60,z),Vector3(.025,.60,.92),Color("#547c8b"))
			box_at(at+Vector3(back+facing*.13,.95,z),Vector3(.25,.08,.62),Color("#a6a69b"))
		board(at+Vector3(back+facing*.07,2.15,0),Vector3(.06,.25,2.2),"SERVIS • AKSESORI",ink,paper,.004,-PI/2)
	# Small counter sign and overhead lighting are visible from the entrance.
	if kind!="warteg":
		box_at(at+Vector3(back+facing*.06,.28,0),Vector3(.10,.38,1.7),wood,false,"wood")

func dorm_life(id:String,cx:float)->void:
	var wood:=Color("#94704f")
	var dark:=Color("#515b54")
	var paper:=Color("#e6d7b7")
	# Bedroom wall details: window frame, curtains, shelf, study lamp and books.
	for z:float in [-2.7,2.7]:
		var wall:=Vector3(cx-5.43,0,z)
		box_at(wall+Vector3(0,1.65,0),Vector3(.10,1.15,1.45),wood,false,"wood")
		box_at(wall+Vector3(.065,1.65,0),Vector3(.04,.98,1.27),Color("#88a4a3"))
		box_at(wall+Vector3(.09,1.65,0),Vector3(.04,1.0,.055),paper)
		box_at(wall+Vector3(.10,1.65,0),Vector3(.04,.05,1.30),paper)
		for side:float in [-1,1]:
			box_at(wall+Vector3(.11,1.65,side*.61),Vector3(.08,1.05,.17),Color("#b5a185") if id=="male" else Color("#c09a8b"))
		box_at(wall+Vector3(.15,1.05,0),Vector3(.34,.09,1.55),wood,false,"wood")
		var deskpos:=Vector3(cx-3.3,0,z-1.1)
		# Desk accessories sit above the desktop, not in the walking path.
		for j:int in range(3):
			box_at(deskpos+Vector3(-.24+float(j)*.14,.88,-.12),Vector3(.11,.20,.19),[Color("#a06d55"),Color("#607d74"),Color("#d1b37a")][j])
		cylinder_at(deskpos+Vector3(.23,.86,-.13),.12,.06,dark)
		rod(deskpos+Vector3(.23,.88,-.13),deskpos+Vector3(.23,1.22,-.13),.018,dark)
		cylinder_at(deskpos+Vector3(.23,1.23,-.13),.13,.09,Color("#d6bb82"))
		# Wall shelf with stacked notebooks.
		box_at(wall+Vector3(.20,2.25,0),Vector3(.35,.07,1.4),wood,false,"wood")
		for j:int in range(5):
			box_at(wall+Vector3(.20,2.40,-.45+float(j)*.20),Vector3(.18,.24,.13),Color("#7b8c75") if j%2==0 else Color("#b88363"))
	# Common room: noticeboard, calendar, cups and laundry supplies.
	board(Vector3(cx+5.46,1.65,2.6),Vector3(.08,.74,1.25),"RUANG BERSAMA",dark,paper,.004,-PI/2)
	box_at(Vector3(cx+4.9,1.19,1.25),Vector3(.44,.14,.42),Color("#81947b"))
	box_at(Vector3(cx+3.3,.75,2.0),Vector3(.30,.06,.42),paper)

# A physical wayfinding board at the kos entrance. No teleport: directions
# refer to the actual street layout and the player can walk there.
func neighborhood_guide()->void:
	var p:=Vector3(-6.05,0,16.1)
	var timber:=Color("#70533d")
	for z:float in [-.58,.58]:
		box_at(p+Vector3(0,.70,z),Vector3(.09,1.40,.09),timber,true,"wood")
	board(p+Vector3(.04,1.48,0),Vector3(.13,.55,1.45),"PETA BABAKAN",Color("#49665b"),Color("#f4e6c6"),.005,PI/2)
	box_at(p+Vector3(0,1.81,0),Vector3(.42,.08,1.58),Color("#8d6044"),false,"metal")
	marks["district_guide"]=Vector3(-5.45,0,16.1)
