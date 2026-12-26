extends Node3D

const SEMESTER=preload("res://scripts/semester_progress.gd")
const DAILY_LIFE=preload("res://scripts/daily_life.gd")
const SAVE_MANAGER=preload("res://scripts/save_manager.gd")

const SAVE_PATH:="user://empat_tahun_p3.json"
const P2_SAVE:="user://empat_tahun_p2.json"
const LEGACY_SAVE:="user://empat_tahun_p1.json"
const MENU_ITEMS:Array[String]=["Nasi ayam","Nasi telur","Nasi sayur"]
const DEFAULT_PROFILE:Dictionary={"name":"Mahasiswa","gender":"male","skin":1,"hair":0,"hair_color":0,"shirt":0,"outfit":"tee","budget":"balanced"}
var chaca_errand:int=0
var neighborhood:Neighborhood
var player:StudentPlayer
var hud:GameHUD
var creator:CharacterCreator
var sun:DirectionalLight3D
var environment:Environment
var atmosphere:DayAtmosphere
var relations:Dictionary={}
var wardrobe:Dictionary={"tee":true}
var weekly_allowance:int=350000
var academic_points:int=0
var academic_count:int=0
var academic_day:int=0
var quiz_index:int=0
var quiz_correct:int=0
var quiz_option_order:Array[int]=[]
var quiz_feedback:PackedStringArray=[]
var quiz_active:bool=false
var last_quiz_score:int=-1
var cart_seller:String=""
var dialog_npc:String=""
var npcs:Dictionary={}
var npc_zones:Dictionary={}
var profile:Dictionary=DEFAULT_PROFILE.duplicate(true)
var zone:String="outside"
var roommate_memory:Dictionary={}
var carrying:bool=false
var day:int=1
var minute:int=480
var cash:int=350000
var energy:int=80
var food:float=75.0
var water:float=75.0
var inventory:Dictionary={}
var decorations:Dictionary={}
var cart:Dictionary={}
var cart_store:String=""
var stage:int=0
var visits:int=0
var friend_count:int=0
var work_day:int=0
var study_count:int=0
var clock_accum:float=0.0
var nearby:String=""
var work_round:int=0
var work_correct:int=0
var order_idx:int=0
var testing:bool=false
var low_detail:bool=OS.has_feature("mobile")
var game_started:bool=false
var save_load_error:String=""
var semester:Dictionary=SEMESTER.fresh()
var daily_progress:Dictionary={}
var settings:ConfigFile=ConfigFile.new()
var camera_speed:int=1
var volume_level:int=100

func _notification(what:int)->void:
	if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_WM_CLOSE_REQUEST] and game_started and not creator.is_open():
		save_game()

func backup_existing_save()->void:
	var old_path:String=existing_save_path()
	if old_path=="" or old_path==SAVE_PATH+".bak" or not FileAccess.file_exists(old_path):return
	var checked:Dictionary=SAVE_MANAGER.read_first_valid([old_path])
	if not bool(checked.get("ok",false)):return
	# A new game must not replace an existing valid backup with an invalid save.
	DirAccess.copy_absolute(ProjectSettings.globalize_path(old_path),ProjectSettings.globalize_path(SAVE_PATH+".bak"))

func _ready() -> void:
	lighting()
	neighborhood=Neighborhood.new()
	add_child(neighborhood)
	neighborhood.build()
	apply_graphics()
	player=StudentPlayer.new()
	player.position=neighborhood.spawn_at("outside")
	add_child(player)
	player.apply_profile(profile)
	spawn_npcs()
	hud=GameHUD.new()
	add_child(hud)
	hud.action.connect(handle_action)
	load_settings()
	creator=CharacterCreator.new()
	add_child(creator)
	creator.accepted.connect(accept_character)
	creator.cancelled.connect(title_screen)
	testing="--self-test" in OS.get_cmdline_user_args()
	set_zone("outside",neighborhood.spawn_at("outside"))
	refresh()
	if testing:call_deferred("self_test")
	else:title_screen()

func lighting() -> void:
	environment=Environment.new()
	environment.background_mode=Environment.BG_COLOR
	environment.background_color=Color("#a5c4c6")
	environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color=Color("#dce3d2")
	environment.ambient_light_energy=.51
	var we:=WorldEnvironment.new()
	we.environment=environment
	add_child(we)
	sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-45,-32,0)
	sun.light_color=Color("#fff0d2")
	sun.light_energy=1.25
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=35
	add_child(sun)
	atmosphere=DayAtmosphere.new()
	add_child(atmosphere)
	atmosphere.setup(environment,sun)

func spawn(id:String,name_text:String,role:String,color:Color,routine:Array,area:String="outside",gender:String="male",style:int=0,skin:Color=Color("#c18b68")) -> void:
	var n:=LocalNPC.new()
	add_child(n)
	n.configure(id,name_text,role,color,routine,gender,style,skin)
	npcs[id]=n
	npc_zones[id]=area
	n.update_schedule(minute,true)

func schedule(at:int,pos:Vector3,act:String)->Dictionary:
	return {"at":at,"pos":pos,"act":act}

func spawn_npcs() -> void:
	spawn("chaca","Ibu Chaca","Pemilik Kos Bone",Color("#c89446"),[
		schedule(0,Vector3(-5.95,0,4.2),"Di area bersama"),
		schedule(720,Vector3(-5.9,0,5.2),"Mengurus kos"),
		schedule(1020,Vector3(-5.95,0,4.2),"Menyapa penghuni")
	],"outside","female",3)
	spawn("ratna","Bu Ratna","Pemilik warteg",Color("#a74d35"),[
		schedule(0,Vector3(5.62,0,4.2),"Persiapan"),
		schedule(720,Vector3(5.62,0,4.65),"Jam makan siang"),
		schedule(960,Vector3(5.62,0,4.2),"Melayani")
	],"outside","female",4)
	spawn("alim","Abah Toto","Pemilik Warung Abah Toto",Color("#b39b64"),[
		schedule(0,Vector3(5.68,0,-4.2),"Menjaga warung"),
		schedule(660,Vector3(5.70,0,-3.75),"Menata stok"),
		schedule(900,Vector3(5.68,0,-4.2),"Melayani")
	],"outside","male",5)
	spawn("nara","Nara","Mahasiswa baru",Color("#6c7d96"),[
		schedule(0,Vector3(-4.7,0,11.8),"Di sekitar kos"),
		schedule(540,Vector3(-4.7,0,0.8),"Eksplorasi"),
		schedule(750,Vector3(-4.7,0,-10.0),"Mencari jajanan"),
		schedule(1020,Vector3(-4.7,0,5.8),"Pulang")
	],"outside","female",2)
	spawn("bimo","Mas Bimo","Penjaga elektronik",Color("#506b91"),[
		schedule(0,Vector3(5.62,0,-24.5),"Menjaga toko"),
		schedule(660,Vector3(5.65,0,-24.05),"Menata barang"),
		schedule(960,Vector3(5.62,0,-24.5),"Melayani")
	],"outside","male",2)
	spawn("ayu","Mbak Ayu","Pemilik Sela Sandang",Color("#864c62"),[schedule(0,Vector3(-7.20,0,-24.55),"Jaga toko")],"outside","female",2)
	spawn("andi","Ibu Sopi","Pemilik lapak gorengan",Color("#c28445"),[schedule(0,Vector3(6.90,0,-9.5),"Menjual gorengan")],"outside","female",4)
	spawn("uni","Kak Uni","Pedagang kopi",Color("#436c62"),[schedule(0,Vector3(6.90,0,-12.0),"Kopi")],"outside","female",4)
	spawn("tono","Pak Tono","Pedagang buah",Color("#8c6946"),[schedule(0,Vector3(6.90,0,-14.5),"Buah")])
	spawn("eko","Pak Eko","Pedagang bakso",Color("#956032"),[schedule(0,Vector3(6.90,0,-17.0),"Bakso")])
	spawn("rina","Rina","Kasir Indoapril",Color("#bd3d34"),[schedule(0,Vector3(6.35,0,14.25),"Kasir")],"outside","female",3)
	spawn("galih","Galih","Kasir Alfamada",Color("#327752"),[schedule(0,Vector3(-7.25,0,-14.6),"Kasir")])
	spawn_resident("dika","Dika","male",Color("#44656a"),0,0)
	spawn_resident("reza","Reza","male",Color("#a3543c"),1,1)
	spawn_resident("nisa","Nisa","female",Color("#6e8858"),4,0)
	spawn_resident("sela","Sela","female",Color("#985c74"),3,1)
	var x:float=Neighborhood.CAMPUS_CENTER
	spawn("maya","Dr. Maya","Dosen PKU",Color("#565771"),[
		schedule(0,Vector3(x+2.8,0,-3.1),"Pendamping mahasiswa"),
		schedule(720,Vector3(x+2.8,0,1.0),"Istirahat"),
		schedule(930,Vector3(x+2.8,0,-3.1),"Pendamping mahasiswa")
	],"campus","female",3)
	spawn("arga","Pak Arga","Dosen pembimbing",Color("#c1a480"),[schedule(0,Vector3(x-5.2,0,-2.2),"Konsultasi")],"campus","male")
	spawn("fikri","Kak Fikri","Mentor orientasi",Color("#b16e33"),[schedule(0,Vector3(x-2.1,0,6),"Menyambut mahasiswa"),schedule(720,Vector3(x-2.1,0,1),"Berkumpul")],"campus","male",1)

func spawn_resident(id:String,name_text:String,gender:String,color:Color,hair:int,index:int) -> void:
	var x:float=Neighborhood.MALE_CENTER if gender=="male" else Neighborhood.FEMALE_CENTER
	var routine:Array
	if index==0:
		routine=[schedule(0,Vector3(x-.65,0,1.0),"Di lorong"),schedule(600,Vector3(x,0,-2.5),"Bersiap kuliah"),schedule(900,Vector3(x,0,2.45),"Bersantai"),schedule(1140,Vector3(x-1.35,0,1.85),"Di ruang bersama")]
	else:
		routine=[schedule(0,Vector3(x+2.15,0,2.65),"Di ruang bersama"),schedule(660,Vector3(x+.2,0,2.45),"Mengambil barang"),schedule(900,Vector3(x,0,-1.8),"Di lorong"),schedule(1140,Vector3(x+1.55,0,-1.85),"Bersantai")]
	spawn(id,name_text,"Teman satu gedung",color,routine,gender,gender,hair,Color("#bc8969") if index==0 else Color("#a97252"))
	for other_id in npcs:
		if npc_zones.get(other_id,"")==gender:
			npcs[id].add_collision_exception_with(npcs[other_id])
			npcs[other_id].add_collision_exception_with(npcs[id])

func opt(label:String,id:String,disabled:bool=false)->Dictionary:
	return {"text":label,"id":id,"disabled":disabled}

func pause_active()->bool:
	return hud.is_open() or creator.is_open()

func _process(delta:float)->void:
	if not is_instance_valid(hud) or not is_instance_valid(creator):return
	player.locked=pause_active()
	if not testing and not pause_active() and minute<1439:
		clock_accum+=delta*2.3
		if clock_accum>=1.0:
			var amount:=int(clock_accum)
			clock_accum-=amount
			advance_time(amount)
	if not pause_active():
		nearby=nearest_target()
		hud.set_prompt(target_label(nearby))
		neighborhood.update_traffic(delta,minute,player.global_position,zone=="outside")
	else:hud.set_prompt("")
	for id in npcs:
		var n:LocalNPC=npcs[id]
		# Names are shown in the interaction prompt, not floating above the street.
		n.nameplate.visible=false
		n.player_at=player.global_position
		n.frozen=pause_active()
	atmosphere.update(delta,day,minute,player.global_position,zone in ["outside","campus"],low_detail)
	var outdoor:bool=zone in ["outside","campus"]
	player.weather_speed=.92 if outdoor and atmosphere.current_weather=="rain" else 1.0
	hud.set_weather(atmosphere.label_text+(" · Institut Buitenzorg" if zone=="campus" else (" · Kos Bone" if zone!="outside" else " · Babakan")))
	if is_instance_valid(neighborhood.cloud_root):
		neighborhood.cloud_root.visible=atmosphere.current_weather!="rain"
		if not pause_active():neighborhood.cloud_root.position.x=sin(float(minute)*.003)*5

func _unhandled_key_input(event:InputEvent)->void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_E:
				if not pause_active():handle_action("interact")
			KEY_M:
				if not pause_active():handle_action("agenda")
			KEY_ESCAPE:
				if creator.is_open():creator.close();title_screen()
				elif hud.is_open():
					if hud.dialog_dismissible:close_dialog()
				else:handle_action("menu")
			KEY_R:
				if not pause_active():handle_action("relations")
			KEY_T:hud.set_mobile(not hud.mobile_mode)

func can_spend_time(amount:int)->bool:
	return amount>0 and minute+amount<=1439

func advance_time(amount:int)->void:
	var prev:int=minute
	minute=mini(1439,minute+maxi(amount,0))
	var elapsed:int=minute-prev
	food=maxf(0,food-float(elapsed)*.085)
	water=maxf(0,water-float(elapsed)*.12)
	if (food<15 or water<15) and prev/30!=minute/30:
		energy=maxi(0,energy-2)
	if prev/15!=minute/15 or amount>=15:
		for n in npcs.values():n.update_schedule(minute,amount>45)
	refresh()

func assigned()->String:return "female" if profile["gender"]=="female" else "male"
func building_name()->String:return "Gedung Putri" if assigned()=="female" else "Gedung Putra"
func can_enter(id:String)->bool:return id==assigned() and stage>=1

func quest_text()->String:
	match stage:
		0:return "Temui Ibu Chaca di halaman Kos Bone."
		1:return "Bawa buku dari koper ke meja kamar." if carrying else "Masuk "+building_name()+" dan ambil buku dari koper."
		2:return "Buka agenda untuk melihat orientasi."
		3:return "Cari makan di Warteg Ratna."
		4:return "Kenali teman kos atau cari part-time. Tidur saat siap."
		_:return "Kunjungi Institut Buitenzorg atau bangun relasi di kawasan kos."

func refresh()->void:
	if is_instance_valid(hud):hud.update_values(day,minute,cash,energy,roundi(food),roundi(water),quest_text())
	if is_instance_valid(player) and is_instance_valid(player.visual):
		player.need_speed=0.72 if minf(food,water)<15 or energy<15 else 1.0
		player.visual.set_mood("thirsty" if water<25 else ("hungry" if food<25 else ("tired" if energy<25 else ("happy" if food>85 and water>65 else "neutral"))))

func set_zone(id:String,at:Vector3)->void:
	zone=id
	neighborhood.set_zone(id)
	for nid in npcs:
		npcs[nid].set_active(npc_zones[nid]==id)
		if npcs[nid].visible:npcs[nid].update_schedule(minute,true)
	player.indoors=id in ["male","female"]
	player.set_backpack_visible(not player.indoors)
	player.teleport(at)
	nearby=""
	if is_instance_valid(hud):hud.set_prompt("")

func nearest_target()->String:
	var best:float=1.90
	var which:String=""
	for id in npcs:
		if npc_zones[id]!=zone:continue
		var d:float=player.global_position.distance_to(npcs[id].global_position)
		if d<best and reach_visible(npcs[id].global_position):best=d;which=str(id)
	for id in neighborhood.marks:
		var at:Vector3=neighborhood.marks[id]
		var d:float=player.global_position.distance_to(at)
		if d<best and reach_visible(at):best=d;which=str(id)
	return which

func reach_visible(at:Vector3)->bool:
	if player.global_position.distance_to(at)<.5:return true
	var ray:=PhysicsRayQueryParameters3D.create(player.global_position+Vector3(0,1.4,0),at+Vector3(0,1.4,0))
	ray.collision_mask=1;ray.exclude=[player.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

func target_label(id:String)->String:
	if npcs.has(id):return "Bicara dengan "+npcs[id].display_name
	if id.begins_with("entry_"):return "Masuk Gedung Putra" if id=="entry_male" else "Masuk Gedung Putri"
	if id.begins_with("exit_"):return "Keluar ke halaman kos"
	if id.begins_with("suitcase_"):return "Ambil buku dari koper" if stage==1 and not carrying else "Periksa koper"
	if id.begins_with("bed_"):return "Gunakan tempat tidur"
	if id.begins_with("desk_"):return "Letakkan buku di meja" if carrying else "Belajar di meja"
	if id.begins_with("lounge_"):return "Bersantai di ruang bersama"
	if id=="district_guide":return "Baca peta Babakan"
	if id.begins_with("counter_"):return "Lihat layanan toko"
	if id=="water_station":return "Minum air gratis"
	if id=="courtyard_rest":return "Duduk di halaman"
	if id=="kiosk":return "Lihat gorengan"
	if id=="coffee":return "Pesan kopi"
	if id=="fruit":return "Beli buah potong"
	if id=="bakso":return "Pesan bakso"
	if id=="clothing":return "Belanja pakaian"
	if id=="indoapril":return "Belanja Indoapril"
	if id=="alfamada":return "Belanja Alfamada"
	if id=="campus_gate":return "Ke Institut Buitenzorg"
	if id=="campus_exit":return "Kembali ke kawasan kos"
	if id=="academic_board":return "Baca agenda PKU"
	if id.begins_with("decor_"):return "Atur dekorasi kamar"
	return ""

func dialog(title_text:String,body:String,choices:Array,dismissible:bool=true)->void:
	# Only the speaking NPC gestures; menus do not animate the whole cast.
	for id in npcs:
		var speaker:LocalNPC=npcs[id]
		if is_instance_valid(speaker.visual):
			speaker.visual.set_social_pose("greet" if speaker.display_name==title_text else "none")
	player.locked=true
	player.reset_touch()
	hud.show_dialog(title_text,body,choices,dismissible)

func close_dialog()->void:
	for id in npcs:
		var speaker:LocalNPC=npcs[id]
		if is_instance_valid(speaker.visual):speaker.visual.set_social_pose("none")
	quiz_active=false
	hud.hide_dialog()
	player.locked=creator.is_open()
	player.reset_touch()
	refresh()

func title_screen()->void:
	game_started=false
	var choices:Array=[opt("Buat karakter & mulai","start")]
	if has_save():choices.append(opt("Lanjutkan permainan","load"))
	choices.append(opt("Pengaturan","settings"))
	dialog("EMPAT TAHUN","HARI 1 · H-7 Orientasi Mahasiswa Baru\n\nSebuah perjalanan baru dimulai di Buitenzorg. Buat karakter, temui Ibu Chaca, dan kenali penghuni Kos Bone.",choices,false)

func accept_character(value:Dictionary)->void:
	backup_existing_save()
	profile=normalize_profile(value)
	new_game(false)
	game_started=true
	dialog("Selamat datang, "+str(profile["name"]),"Kamu tinggal di Kos Bone, "+building_name()+". Anggaran awal Rp"+hud.money_text(cash)+"; uang kos dan kuliah sudah dianggap dibayar pada prolog ini.\n\nTemui Ibu Chaca untuk menerima kunci kamar.",[opt("Mulai","close")])

func normalize_profile(value:Dictionary)->Dictionary:
	return {"name":str(value.get("name","Mahasiswa")).substr(0,24),"gender":"female" if str(value.get("gender","male"))=="female" else "male","skin":clampi(int(value.get("skin",1)),0,3),"hair":clampi(int(value.get("hair",0)),0,5),"face":clampi(int(value.get("face",0)),0,19),"hair_color":clampi(int(value.get("hair_color",0)),0,2),"shirt":clampi(int(value.get("shirt",0)),0,4),"outfit":str(value.get("outfit","tee")) if str(value.get("outfit","tee")) in StudentLife.CLOTHES else "tee","budget":str(value.get("budget","balanced")) if str(value.get("budget","balanced")) in StudentLife.BUDGETS else "balanced"}

func try_enter(id:String)->void:
	if id!=assigned():
		dialog("Kos Bone","Gedung ini diperuntukkan bagi penghuni "+("putri" if id=="female" else "putra")+". Kamar kamu ada di "+building_name()+". Gunakan area bersama untuk bertemu penghuni lain.",[opt("Baik","close")])
	elif stage==0:
		dialog("Pintu gedung","Temui Ibu Chaca dahulu untuk menerima kunci kamar.",[opt("Baik","close")])
	else:
		close_dialog()
		set_zone(id,neighborhood.spawn_at(id))
		hud.show_toast("Kos Bone · "+building_name())

func interact(id:String)->void:
	if id=="district_guide":
		dialog("Peta Babakan","Dari Kos Bone, jalan utama membentang ke arah kampus.\n\nKe utara: Alfamada, Sela Sandang, Bimo Elektronik, lalu gerbang Institut Buitenzorg.\n\nDi seberang kos: Warteg Ratna dan Warung Abah Toto. Deretan gerobak berada di sisi yang sama.\n\nKe selatan: Indoapril.\n\nBangunan kos putra dan putri berada di halaman yang sama.",[opt("Tutup","close")]);return
	if id.begins_with("counter_"):
		var counters:Dictionary={"counter_warteg":"ratna","counter_warung":"alim","counter_electronics":"bimo","counter_alfamada":"alfamada","counter_indoapril":"indoapril","counter_fashion":"clothing"}
		if counters.has(id):interact(str(counters[id]));return
	dialog_npc=id if npcs.has(id) else ""
	if npcs.has(id):meet_npc(id)
	if id=="campus_gate" and zone=="outside":
		close_dialog();set_zone("campus",neighborhood.spawn_at("campus"));hud.show_toast("Institut Buitenzorg · Area PKU");return
	if id=="campus_exit" and zone=="campus":
		close_dialog();set_zone("outside",Vector3(-4.1,.13,-32.6));return
	if id=="water_station":
		dialog("Titik air Kos Bone","Isi ulang air minum gratis di halaman kos.",[opt("Minum · 3 menit","courtyard_drink"),opt("Kembali","close")]);return
	if id=="courtyard_rest":
		dialog("Bangku halaman","Duduk sebentar di halaman Kos Bone.",[opt("Istirahat · 15 menit","rest"),opt("Kembali","close")]);return
	if id=="academic_board":
		if chaca_errand==1:
			dialog("Papan pengumuman","Jadwal orientasi sudah terpasang. Kamu bisa mencatat lokasi registrasi untuk Bu Chaca.",[opt("Catat lokasi · 5 menit","errand_note",not can_spend_time(5)),opt("Lihat proyek","project_board"),opt("Tutup","close")]);return
		show_project_board();return
	if id in ["clothing","ayu"]:
		if minute>=540 and minute<1200:show_clothes()
		else:dialog("Sela Sandang","Toko buka 09.00–20.00.",[opt("Tutup","close")])
		return
	if id in ["indoapril","rina","alfamada","galih"]:
		var store:String="indoapril" if id in ["indoapril","rina"] else "alfamada"
		open_cart(store);return
	if id in ["coffee","uni","fruit","tono","bakso","eko","kiosk","andi"]:
		var key:String="kiosk" if id in ["kiosk","andi"] else ("coffee" if id in ["coffee","uni"] else ("fruit" if id in ["fruit","tono"] else "bakso"))
		show_stall(key);return
	if id in ["maya","arga","fikri"]:
		var n:LocalNPC=npcs[id]
		var choices:Array=[opt("Ngobrol · 10 menit","social_"+id)]
		if id=="maya":choices.append(opt("Latihan PKU · 35 menit","quiz_start",academic_day==day or energy<10))
		if id=="arga":choices.append(opt("Konsultasi jadwal · 15 menit","consult"))
		choices.append(opt("Pamit","close"))
		dialog(n.display_name,personal_line(id),choices);return
	if id.begins_with("entry_"):try_enter(id.trim_prefix("entry_"));return
	if id.begins_with("exit_"):
		if zone==assigned():
			close_dialog();set_zone("outside",neighborhood.exit_at(zone))
		return
	if id.begins_with("suitcase_"):
		if stage==1 and zone==assigned() and not carrying:
			carrying=true
			player.set_carrying(true)
			neighborhood.show_source_book(assigned(),false)
			advance_time(5)
			hud.show_toast("Buku diambil. Bawa ke meja kamar.")
		elif carrying:hud.show_toast("Buku sedang kamu bawa.")
		else:dialog("Koper","Barangmu sudah tertata.",[opt("Tutup","close")])
		return
	if id.begins_with("bed_"):
		if stage<1:dialog("Tempat tidur","Temui Ibu Chaca dan terima kunci kamar dahulu.",[opt("Baik","close")])
		else:dialog("Tempat tidur","Akhiri hari, pulihkan energi dan simpan progres?",[opt("Tidur sampai besok pagi","sleep"),opt("Belum","close")])
		return
	if id.begins_with("desk_"):
		if carrying and stage==1 and zone==assigned():
			carrying=false
			player.set_carrying(false)
			neighborhood.show_placed_book(assigned(),true)
			stage=2
			advance_time(15)
			hud.show_toast("Buku sudah ditaruh. Buka agenda [M].")
		else:dialog("Meja belajar","Panduan orientasi dan catatan awal semester. Kamu bisa mulai membiasakan diri belajar.",[opt("Baca panduan · 25 menit","study"),opt("Nanti","close")])
		return
	if id.begins_with("decor_"):
		show_decor();return
	if id.begins_with("lounge_"):
		dialog("Ruang bersama","Ruang santai penghuni kos. Duduk sebentar atau kenalan dengan teman satu gedung.",[opt("Istirahat · 15 menit","rest"),opt("Kembali","close")])
		return
	if npc_zones.get(id,"") in ["male","female"]:
		var n:LocalNPC=npcs[id]
		var count:int=int(roommate_memory.get(id,0))
		var line:String=personal_line(id)
		if count>0:line=personal_line(id)
		if count>2:line="Kamu mulai betah, ya? Besok coba kita bareng cari makan kalau jadwalnya cocok."
		dialog(n.display_name,line,[opt("Ngobrol · 10 menit","roommate_"+id),opt("Sampai nanti","close")])
		return
	match id:
		"chaca":
			if stage==0:dialog("Ibu Chaca","Selamat datang di Kos Bone, "+str(profile["name"])+". Kamarmu ada di "+building_name()+". Gedung putra dan putri berdampingan, tapi kamarnya terpisah. Kenalan juga sama penghuni lain, ya. Kalau lapar, ada warteg di seberang jalan.",[opt("Terima kunci kamar","key"),opt("Nanti, Bu","close")])
			else:
				var choices:Array=[opt("Ngobrol · 10 menit","social_chaca")]
				var line:String=personal_line(id)
				if stage>=2 and chaca_errand==0:
					line="Kalau sempat, boleh bantu Ibu cek lokasi registrasi di papan pengumuman kampus? Ada anak kos baru yang bertanya."
					choices.append(opt("Iya, Bu. Nanti saya cek.","errand_offer",not can_spend_time(5)))
				elif chaca_errand==1:
					line="Papan pengumumannya di area kampus, dekat tempat kegiatan akademik. Santai saja kalau kamu sedang sibuk."
				elif chaca_errand==2:
					line="Sudah sempat cek papan pengumuman, Nak?"
					choices.append(opt("Sampaikan catatan","errand_return",not can_spend_time(5)))
				elif chaca_errand==3:line="Makasih sudah bantu, ya. Anak baru jadi nggak perlu bingung cari tempat registrasi."
				choices.append(opt("Terima kasih, Bu","close"))
				dialog("Ibu Chaca",line,choices)
		"ratna":
			var welcome:String="Mau makan apa? Pilih nasi dan lauk sendiri." if visits==0 else "Eh, "+str(profile["name"])+"! Mampir lagi, ya."
			var emergency:bool=stage==3 and cash<2000
			if minute<420 or minute>=1230:
				var closed_choices:Array=[opt("Baik, Bu","close")]
				if emergency:closed_choices.insert(0,opt("Terima bantuan makan darurat","emergency_meal"))
				dialog("Bu Ratna","Warung tutup dahulu. Besok buka pukul 07.00." + (" Kamu terlihat belum sempat makan. Ibu siapkan satu porsi bantuan agar kamu bisa melanjutkan orientasi." if emergency else ""),closed_choices)
			else:
				var ratna_choices:Array=[opt("Pilih nasi, lauk & minuman","meal_menu"),opt("Tanya pekerjaan · Rp35.000/shift","work_offer",not can_work()),opt("Ngobrol · 10 menit","social_ratna"),opt("Pamit","close")]
				if emergency:ratna_choices.insert(0,opt("Minta bantuan makan darurat","emergency_meal"))
				dialog("Warteg Ratna",welcome,ratna_choices)
		"alim":dialog("Abah Toto",personal_line(id),[opt("Belanja","shop_madura"),opt("Ngobrol · 10 menit","social_alim"),opt("Pamit","close")])
		"bimo":
			if minute>=540 and minute<1200:dialog("Mas Bimo",personal_line(id),[opt("Belanja elektronik","shop_electronics"),opt("Ngobrol · 10 menit","social_bimo"),opt("Pamit","close")])
			else:dialog("Bimo Elektronik","Toko buka pukul 09.00–20.00.",[opt("Baik","close")])
		"kiosk":dialog("Gorengan Ibu Sopi","Pisang goreng hangat. Lima ribu satu porsi.",[opt("Beli jajanan · Rp5.000","snack",cash<5000 or minute<480 or minute>=1200),opt("Pamit","close")])
		"nara":
			var speech:String="Hai, aku Nara. Kamu mahasiswa baru juga? Jalan ke kampus mana, ya?" if friend_count==0 else "Eh, "+str(profile["name"])+"! Orientasi sebentar lagi, nih."
			dialog("Nara",speech,[opt("Ngobrol · 10 menit","talk_nara"),opt("Sampai nanti","close")])

func handle_action(id:String)->void:
	if id.begins_with("project_"):
		complete_semester_project(id.trim_prefix("project_"));return
	if id.begins_with("semester_week_"):
		show_semester_week(id.trim_prefix("semester_week_").to_int());return
	if id.begins_with("rel_"):
		show_relation_detail(id.trim_prefix("rel_"));return
	if id.begins_with("social_"):
		socialize(id.trim_prefix("social_"));return
	if id.begins_with("buycloth_"):
		buy_clothing(id.trim_prefix("buycloth_"));return
	if id.begins_with("wear_"):
		wear_clothing(id.trim_prefix("wear_"));return
	if id.begins_with("stallbuy_"):
		buy_stall(id.trim_prefix("stallbuy_"));return
	if id.begins_with("quiz_") and id!="quiz_start":
		answer_quiz(id.trim_prefix("quiz_").to_int());return
	if id.begins_with("cart_add_"):
		cart_add(id.trim_prefix("cart_add_"));return
	if id.begins_with("use_"):
		use_item(id.trim_prefix("use_"));return
	if id.begins_with("place_"):
		toggle_decor(id.trim_prefix("place_"));return
	if id.begins_with("roommate_"):
		var key:String=id.trim_prefix("roommate_")
		if npc_zones.get(key,"")==zone and zone==assigned():
			roommate_memory[key]=int(roommate_memory.get(key,0))+1
			add_relation(key,8)
			advance_time(10)
			mark_daily("social");semester_event("social")
			hud.show_toast(npcs[key].display_name+" mengingat percakapan kalian")
		close_dialog();return
	match id:
		"errand_offer":
			if chaca_errand==0 and stage>=2 and can_spend_time(5):
				chaca_errand=1;advance_time(5);close_dialog();hud.show_toast("Janji: cek papan pengumuman kampus untuk Bu Chaca")
			else:close_dialog()
		"errand_note":
			if chaca_errand==1 and zone=="campus" and can_spend_time(5):
				chaca_errand=2;advance_time(5);close_dialog();hud.show_toast("Catatan didapat. Kembali ke Bu Chaca.")
			else:close_dialog()
		"errand_return":
			if chaca_errand==2 and zone=="outside" and can_spend_time(5):
				chaca_errand=3;add_relation("chaca",8);advance_time(5);close_dialog();hud.show_toast("Janji ditepati · Bu Chaca mengingat bantuanmu")
			else:close_dialog()
		"project_board":show_project_board()
		"start":
			close_dialog();creator.open(profile);player.locked=true
		"close":quiz_active=false;close_dialog()
		"interact":
			if not pause_active():interact(nearest_target())
		"key":
			if stage==0:stage=1
			add_relation("chaca",8)
			close_dialog();hud.show_toast("Kunci "+building_name()+" diterima")
		"unpack":
			if stage==1 and zone==assigned():
				stage=2;advance_time(20)
			close_dialog();hud.show_toast("Barang rapi. Buka agenda [M].")
		"semester":show_semester()
		"daily":show_daily()
		"daily_claim_social","daily_claim_study","daily_claim_food","daily_claim_work":
			claim_daily(id.trim_prefix("daily_claim_"))
		"agenda":
			if stage==2:stage=3;refresh()
			dialog("Agenda · Hari %d" % day,str(profile["name"])+" · "+building_name()+"\n"+("Orientasi: Hari 8" if day<8 else "Masa orientasi dimulai") +"\nAnggaran mingguan Rp"+hud.money_text(weekly_allowance)+"\nLatihan PKU: "+str(academic_count)+" selesai · Poin "+str(academic_points)+("\nSkor terakhir "+str(last_quiz_score)+"/100" if last_quiz_score>=0 else "")+"\n\n"+quest_text()+("\n"+["","Janji: cek papan pengumuman kampus.","Janji: lapor ke Ibu Chaca.","Bantuan untuk Ibu Chaca selesai."][chaca_errand] if chaca_errand>0 else ""),[opt("Jurnal semester","semester"),opt("Peluang hari ini","daily"),opt("Relasi","relations"),opt("Kembali","close")])
		"meal_menu":open_cart("meal")
		"shop_madura":open_cart("madura")
		"shop_electronics":open_cart("electronics")
		"relations":show_relationships()
		"wardrobe":show_wardrobe()
		"quiz_start":start_quiz()
		"consult":
			add_relation("arga",6);advance_time(15);semester_event("study");close_dialog();hud.show_toast("Saran jadwal akademik diterima")
		"cart_clear":cart.clear();show_cart()
		"cart_pay":checkout_cart()
		"bag":show_bag()
		"decor":show_decor()
		"snack":
			if cash>=5000 and minute>=480 and minute<1200:
				cash-=5000;advance_time(10);food=minf(100,food+18);refresh();hud.show_toast("-Rp5.000 · Kenyang +18")
			close_dialog()
		"talk_nara":
			friend_count+=1;add_relation("nara",8);advance_time(10);close_dialog();hud.show_toast("Nara mengingat percakapan kalian")
		"study":
			study_count+=1;energy=maxi(0,energy-5);advance_time(25);mark_daily("study");semester_event("study");close_dialog();hud.show_toast("Persiapan orientasi · "+str(study_count)+" kali belajar")
		"courtyard_drink":
			if can_spend_time(3):
				advance_time(3);water=minf(100,water+25);refresh();hud.show_toast("Minum air · Haus +25")
			close_dialog()
		"rest":
			if can_spend_time(15):energy=mini(100,energy+6);advance_time(15);close_dialog();hud.show_toast("Istirahat · Energi +6")
			else:close_dialog();hud.show_toast("Sudah terlalu malam untuk beristirahat")
		"emergency_meal":
			if stage==3 and cash<2000:
				stage=4;food=maxf(food,65);water=maxf(water,55);visits+=1
				close_dialog();refresh();hud.show_toast("Bantuan makan dari Bu Ratna · Tutorial makan selesai")
			else:close_dialog()
		"work_offer":
			if can_work():dialog("Shift pertama","Bu Ratna butuh bantuan untuk tiga pesanan.\nWaktu 75 menit · energi -20 · upah maksimal Rp35.000.",[opt("Mulai shift","work_start"),opt("Batal","close")])
			else:close_dialog()
		"work_start":
			if can_work():work_round=0;work_correct=0;next_order()
			else:close_dialog()
		"order_ready":
			dialog("Shift · Pilih pesanan","Apa yang tadi dipesan pelanggan?",[opt(MENU_ITEMS[0],"order0"),opt(MENU_ITEMS[1],"order1"),opt(MENU_ITEMS[2],"order2")])
		"order0","order1","order2":
			if work_round<3:
				if int(id.right(1))==order_idx:work_correct+=1
				work_round+=1
				if work_round>=3:finish_work()
				else:next_order()
		"sleep":
			if stage>=1 and zone==assigned():
				day+=1;review_semester();minute=420;energy=100;food=maxf(15,food-20);water=maxf(15,water-25)
				if stage>=4:stage=5
				clock_accum=0
				if posmod(day-1,7)==0:cash+=weekly_allowance
				for n in npcs.values():n.update_schedule(minute,true)
				set_zone(assigned(),neighborhood.bed_at(assigned()))
				save_game()
				if day==8:dialog("Orientasi Mahasiswa Baru","Hari pertama orientasi dimulai di Institut Buitenzorg. Temui Kak Fikri untuk arahan kegiatan dan Dr. Maya untuk latihan PKU. Bawa agenda dan atur kebutuhan harianmu.",[opt("Buka agenda","agenda"),opt("Mulai hari","close")],false)
				else:dialog("Hari %d · Pagi" % day,"Hari baru di Kos Bone. Tutorial yang belum selesai tetap tercatat. Kunjungi Institut Buitenzorg untuk latihan PKU dan kenalan dengan dosen. Anggaran baru masuk setiap tujuh hari.",[opt("Mulai hari","close")],false)
			else:close_dialog()
		"menu":dialog("Menu","Permainan dijeda. Progres tersimpan otomatis saat tidur, aplikasi dijeda, atau ditutup. Gunakan Simpan progres untuk membuat simpanan manual.",[opt("Lanjut","close"),opt("Simpan progres","save"),opt("Muat simpanan","load",not has_save()),opt("Pengaturan","settings"),opt("Mulai baru","confirm_reset")])
		"save":
			var done:bool=save_game()
			close_dialog();hud.show_toast("Progres tersimpan" if done else "Gagal menyimpan")
		"load":
			if load_game():close_dialog();hud.show_toast("Progres dimuat")
			else:dialog("Simpanan tidak tersedia",save_load_error if save_load_error!="" else "Simpanan tidak valid atau tidak ditemukan. File asli tidak diubah.",[opt("Kembali","close")])
		"settings":show_settings()
		"settings_back":
			if game_started:handle_action("menu")
			else:title_screen()
		"volume_down":volume_level=maxi(0,volume_level-25);apply_settings();show_settings()
		"volume_up":volume_level=mini(100,volume_level+25);apply_settings();show_settings()
		"camera_speed":camera_speed=(camera_speed+1)%3;apply_settings();show_settings()
		"toggle_mobile":hud.set_mobile(not hud.mobile_mode);apply_settings();show_settings()
		"toggle_graphics":low_detail=not low_detail;apply_settings();show_settings()
		"confirm_reset":dialog("Mulai permainan baru?","Buat karakter baru. Simpanan lama tidak ditimpa sampai kamu menyimpan lagi.",[opt("Buat karakter","start"),opt("Batal","close")])
		_:close_dialog()
	refresh()

func load_settings()->void:
	if settings.load("user://settings.cfg")==OK:
		low_detail=bool(settings.get_value("display","low_detail",low_detail))
		camera_speed=clampi(int(settings.get_value("camera","speed",1)),0,2)
		volume_level=clampi(int(settings.get_value("audio","volume",100)),0,100)
		hud.set_mobile(bool(settings.get_value("controls","touch",hud.mobile_mode)))
	apply_settings(false)

func apply_settings(persist:bool=true)->void:
	apply_graphics()
	player.camera_sensitivity=[0.65,1.0,1.4][camera_speed]
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(0.0001,float(volume_level)/100.0)))
	AudioServer.set_bus_mute(0,volume_level==0)
	if persist:
		settings.set_value("display","low_detail",low_detail)
		settings.set_value("camera","speed",camera_speed)
		settings.set_value("audio","volume",volume_level)
		settings.set_value("controls","touch",hud.mobile_mode)
		if settings.save("user://settings.cfg")!=OK:hud.show_toast("Pengaturan gagal disimpan")

func show_settings()->void:
	dialog("Pengaturan","Tampilan, kontrol, dan audio. Perubahan diterapkan langsung.",[
		opt("Grafis: "+("Hemat" if low_detail else "Standar"),"toggle_graphics"),
		opt("Kamera: "+["Pelan","Normal","Cepat"][camera_speed],"camera_speed"),
		opt("Volume utama: %d%%  −" % volume_level,"volume_down",volume_level==0),
		opt("Volume utama: %d%%  +" % volume_level,"volume_up",volume_level==100),
		opt("Kontrol: "+("Sentuh" if hud.mobile_mode else "Keyboard"),"toggle_mobile"),
		opt("Kembali","settings_back")])

func apply_graphics()->void:
	sun.shadow_enabled=not low_detail
	neighborhood.set_reduced_detail(low_detail)
	Engine.max_fps=30 if low_detail else 60

func can_work()->bool:
	return stage>=4 and work_day!=day and minute>=420 and minute+75<=1439 and energy>=20 and food>=15 and water>=15

func next_order()->void:
	order_idx=[1,2,0][work_round]
	dialog("Shift · Warteg Ratna","Pelanggan %d dari 3\n\n“Bu, saya pesan %s, ya.”\n\nIngat pesanan, lalu pilih saat siap." % [work_round+1,MENU_ITEMS[order_idx]],[opt("Saya ingat pesanan","order_ready")])

func finish_work()->void:
	var wage:int=work_correct*10000+(5000 if work_correct==3 else 0)
	add_relation("ratna",5)
	cash+=wage;energy=maxi(0,energy-20);work_day=day;advance_time(75);mark_daily("work");semester_event("work")
	dialog("Shift selesai","Pesanan benar %d/3 · Upah Rp%s · Energi -20." % [work_correct,hud.money_text(wage)],[opt("Terima upah","close")])
	hud.show_toast("+Rp"+hud.money_text(wage))

func existing_save_path()->String:
	# P1/P2 used the application name as Godot's user-data directory.
	# Prefer P3, then the current folder, then the two old sibling folders.
	var base:String=OS.get_user_data_dir().get_base_dir()
	for path:String in [SAVE_PATH,base.path_join("Empat Tahun — P3").path_join("empat_tahun_p3.json"),P2_SAVE,LEGACY_SAVE,base.path_join("Empat Tahun — P2").path_join("empat_tahun_p2.json"),base.path_join("Empat Tahun — P1").path_join("empat_tahun_p1.json")]:
		if FileAccess.file_exists(path):return path
	return ""

func has_save()->bool:
	return existing_save_path()!=""

func new_game(update_profile:bool=true)->void:
	if update_profile:profile=DEFAULT_PROFILE.duplicate(true)
	var budget:Dictionary=StudentLife.BUDGETS[profile.get("budget","balanced")]
	weekly_allowance=int(budget["weekly"])
	chaca_errand=0
	relations.clear();wardrobe={"tee":true};profile["outfit"]="tee"
	academic_points=0;academic_count=0;academic_day=0;last_quiz_score=-1;quiz_active=false
	day=1;minute=480;cash=int(budget["start"]);energy=80;food=75;water=75;inventory.clear();decorations.clear();cart.clear();neighborhood.apply_decor(assigned(),decorations);stage=0;visits=0;friend_count=0;work_day=0;study_count=0;clock_accum=0.0
	roommate_memory.clear()
	daily_progress.clear()
	semester=SEMESTER.fresh()
	carrying=false
	player.set_carrying(false)
	neighborhood.show_placed_book(assigned(),false)
	neighborhood.show_source_book(assigned(),true)
	player.apply_profile(profile)
	for n in npcs.values():n.update_schedule(minute,true)
	set_zone("outside",neighborhood.spawn_at("outside"))
	refresh()

func save_game(path:String=SAVE_PATH)->bool:
	if testing and path==SAVE_PATH:path="user://p3_self_test.json"
	var p:=player.global_position
	var data:Dictionary={"version":4,"chaca_errand":chaca_errand,"semester":semester,"daily_progress":daily_progress,"relations":relations,"wardrobe":wardrobe,"weekly_allowance":weekly_allowance,"academic_points":academic_points,"academic_count":academic_count,"academic_day":academic_day,"last_quiz_score":last_quiz_score,"low_detail":low_detail,"food":food,"water":water,"inventory":inventory,"decorations":decorations,"profile":profile,"zone":zone,"roommate_memory":roommate_memory,"carrying":carrying,"day":day,"minute":minute,"cash":cash,"energy":energy,"stage":stage,"visits":visits,"friend_count":friend_count,"study_count":study_count,"work_day":work_day,"position":[p.x,p.y,p.z],"camera_yaw":player.camera_yaw}
	return SAVE_MANAGER.write_atomic(path,data)

func load_game(path:String=SAVE_PATH)->bool:
	save_load_error=""
	var candidates:Array[String]=[]
	if path==SAVE_PATH:
		candidates=[SAVE_PATH,SAVE_PATH+".bak"]
		var base:String=OS.get_user_data_dir().get_base_dir()
		candidates.append(base.path_join("Empat Tahun — P3").path_join("empat_tahun_p3.json"))
		candidates.append(base.path_join("Empat Tahun — P3").path_join("empat_tahun_p3.json.bak"))
		candidates.append(P2_SAVE);candidates.append(P2_SAVE+".bak")
		candidates.append(LEGACY_SAVE);candidates.append(LEGACY_SAVE+".bak")
		candidates.append(base.path_join("Empat Tahun — P2").path_join("empat_tahun_p2.json"))
		candidates.append(base.path_join("Empat Tahun — P1").path_join("empat_tahun_p1.json"))
	else:candidates=[path,path+".bak"]
	var result:Dictionary=SAVE_MANAGER.read_first_valid(candidates)
	if not bool(result.get("ok",false)):
		save_load_error=str(result.get("error","Simpanan tidak valid atau tidak ditemukan."))
		return false
	var data:Dictionary=result["data"]
	profile=normalize_profile(data.get("profile",{}))
	relations.clear()
	var stored_rel:Dictionary=data.get("relations",{})
	for key in CastDesign.PEOPLE:
		if stored_rel.get(key,null) is Dictionary:
			var r:Dictionary=stored_rel[key]
			relations[key]={"score":clampi(int(r.get("score",0)),0,100),"day":maxi(0,int(r.get("day",0))),"gain":clampi(int(r.get("gain",0)),0,12),"talks":maxi(0,int(r.get("talks",0)))}
	wardrobe={"tee":true}
	var stored_wardrobe:Dictionary=data.get("wardrobe",{})
	for key in StudentLife.CLOTHES:
		if bool(stored_wardrobe.get(key,false)):wardrobe[key]=true
	if not bool(wardrobe.get(profile["outfit"],false)):profile["outfit"]="tee"
	weekly_allowance=maxi(0,int(data.get("weekly_allowance",StudentLife.BUDGETS[profile["budget"]]["weekly"])))
	academic_points=maxi(0,int(data.get("academic_points",0)));academic_count=maxi(0,int(data.get("academic_count",0)));academic_day=maxi(0,int(data.get("academic_day",0)));last_quiz_score=clampi(int(data.get("last_quiz_score",-1)),-1,100);quiz_active=false
	player.apply_profile(profile)
	low_detail=bool(data.get("low_detail",OS.has_feature("mobile")));apply_graphics()
	food=clampf(float(data.get("food",75)),0,100)
	water=clampf(float(data.get("water",75)),0,100)
	inventory.clear();decorations.clear()
	var stored:Dictionary=data.get("inventory",{})
	for key in StudentEconomy.GOODS:
		if stored.has(key):inventory[key]=clampi(int(stored[key]),0,999)
	var stored_decor:Dictionary=data.get("decorations",{})
	for key in StudentEconomy.DECOR:
		if bool(stored_decor.get(key,false)) and int(inventory.get(key,0))>0:decorations[key]=true
	neighborhood.apply_decor(assigned(),decorations)
	day=maxi(1,int(data.get("day",1)));minute=clampi(int(data.get("minute",480)),0,1439);cash=maxi(0,int(data.get("cash",350000)));energy=clampi(int(data.get("energy",80)),0,100);stage=clampi(int(data.get("stage",0)),0,5)
	visits=maxi(0,int(data.get("visits",0)));friend_count=maxi(0,int(data.get("friend_count",0)));work_day=maxi(0,int(data.get("work_day",0)));study_count=maxi(0,int(data.get("study_count",0)))
	roommate_memory=data.get("roommate_memory",{})
	chaca_errand=clampi(int(data.get("chaca_errand",0)),0,3) if data.get("chaca_errand",0) is int or data.get("chaca_errand",0) is float else 0
	semester=SEMESTER.clean(data.get("semester",{}))
	review_semester()
	daily_progress={}
	var saved_daily:Variant=data.get("daily_progress",{})
	if saved_daily is Dictionary and int(saved_daily.get("day",0))==day:
		for goal:Dictionary in DAILY_LIFE.daily(day):
			var key:String=str(goal["id"])
			var status:int=clampi(int(saved_daily.get(key,0)),0,2)
			daily_progress[key]=status
		daily_progress["day"]=day
	carrying=bool(data.get("carrying",false)) and stage==1
	player.set_carrying(carrying)
	neighborhood.show_placed_book(assigned(),stage>=2)
	neighborhood.show_source_book(assigned(),stage<2 and not carrying)
	var saved_zone:String=str(data.get("zone","outside"))
	if saved_zone not in [assigned(),"outside","campus"]:saved_zone="outside"
	var pos:Array=data.get("position",[])
	var at:Vector3=neighborhood.spawn_at(saved_zone)
	if pos.size()==3 and int(data.get("version",0))>=4:
		var candidate:=Vector3(float(pos[0]),maxf(float(pos[1]),.12),float(pos[2]))
		if (saved_zone=="outside" and absf(candidate.x)<23 and absf(candidate.z)<37) or (saved_zone==assigned() and absf(candidate.x-neighborhood.spawn_at(saved_zone).x)<5.4 and absf(candidate.z)<4.85) or (saved_zone=="campus" and absf(candidate.x-Neighborhood.CAMPUS_CENTER)<11.5 and absf(candidate.z)<13):at=candidate
	set_zone(saved_zone,at)
	player.camera_yaw=float(data.get("camera_yaw",0));clock_accum=0
	for n in npcs.values():n.update_schedule(minute,true)
	game_started=true
	refresh();return true


func open_cart(store:String)->void:
	cart_store=store
	cart_seller={"meal":"ratna","madura":"alim","electronics":"bimo","indoapril":"rina","alfamada":"galih"}.get(store,"")
	if cart_seller!="":meet_npc(cart_seller)
	cart.clear()
	if store=="meal":cart["rice"]=1
	show_cart()

func valid_cart_entries()->Array:
	if cart_store=="meal":return StudentEconomy.FOOD.keys()
	if cart_store=="madura":return StudentEconomy.MADURA
	if cart_store=="electronics":return StudentEconomy.ELECTRONICS
	if cart_store in ["indoapril","alfamada"]:return StudentEconomy.GROCERIES
	return []

func cart_add(key:String)->void:
	if key not in valid_cart_entries():return
	var limit:int=1 if cart_store=="meal" or key in StudentEconomy.DECOR else 5
	if key in StudentEconomy.DECOR and int(inventory.get(key,0))>0:return
	var quantity:int=int(cart.get(key,0))+1
	if quantity>limit:cart.erase(key)
	else:cart[key]=quantity
	show_cart()

func show_cart()->void:
	var meal:bool=cart_store=="meal"
	var catalog:Dictionary=StudentEconomy.FOOD if meal else StudentEconomy.GOODS
	var info:Dictionary=StudentEconomy.total(cart,catalog)
	var choices:Array=[]
	var title:String="Warteg Ratna — Pilih menu" if meal else ("Warung Abah Toto" if cart_store=="madura" else ("Bimo Elektronik" if cart_store=="electronics" else ("Indoapril" if cart_store=="indoapril" else "Alfamada")))
	var body:String="Keranjang: %d item · Rp%s / Rp%s" % [info["count"],hud.money_text(info["price"]),hud.money_text(cash)]
	if meal:body+="
Kenyang +%d · Hidrasi +%d. Ketuk untuk pilih/batal." % [info["food"],info["water"]]
	else:body+="
Ketuk barang untuk menambah jumlah; setelah batas, kembali ke nol."
	choices.append(opt("Bayar Rp"+hud.money_text(info["price"]),"cart_pay",int(info["price"])<=0 or int(info["price"])>cash or (meal and int(info["food"])==0 and int(info["water"])==0)))
	for key in valid_cart_entries():
		var item:Dictionary=catalog[key]
		var qty:int=int(cart.get(key,0))
		var owned:bool=not meal and key in StudentEconomy.DECOR and int(inventory.get(key,0))>0
		var stats:String=""
		if int(item.get("food",0))>0:stats+=" · K+%d" % item["food"]
		if int(item.get("water",0))>0:stats+=" · H+%d" % item["water"]
		choices.append(opt("%s %s · Rp%s%s" % ["[Dimiliki]" if owned else ("[%d]" % qty),item["name"],hud.money_text(item["price"]),stats],"cart_add_"+key,owned))
	choices.append(opt("Kosongkan keranjang","cart_clear"))
	choices.append(opt("Batal","close"))
	dialog(title,body,choices)

func checkout_cart()->void:
	var meal:bool=cart_store=="meal"
	var catalog:Dictionary=StudentEconomy.FOOD if meal else StudentEconomy.GOODS
	for key in cart:
		if key not in valid_cart_entries():return
		if key in StudentEconomy.DECOR and int(inventory.get(key,0))>0:return
	var info:Dictionary=StudentEconomy.total(cart,catalog)
	var price:int=int(info["price"])
	if price<=0 or price>cash:return
	if meal and (minute<420 or minute>=1230):return
	if cart_store=="electronics" and (minute<540 or minute>=1200):return
	cash-=price
	if cart_seller!="":add_relation(cart_seller,3)
	if meal:
		advance_time(20)
		food=minf(100,food+float(info["food"]));water=minf(100,water+float(info["water"]))
		energy=mini(100,energy+mini(8,int(info["food"])/5))
		if int(info["food"])>0:
			visits+=1
			mark_daily("food")
			if stage==3:stage=4
		hud.show_toast("-Rp%s · Kenyang +%d · Hidrasi +%d" % [hud.money_text(price),info["food"],info["water"]])
	else:
		for key in cart:inventory[key]=int(inventory.get(key,0))+int(cart[key])
		advance_time(5)
		hud.show_toast("-Rp%s · Barang masuk tas" % hud.money_text(price))
	cart.clear()
	close_dialog()

func show_bag()->void:
	var choices:Array=[]
	var contents:PackedStringArray=[]
	for key in inventory:
		var count:int=int(inventory[key])
		if count<=0 or not StudentEconomy.GOODS.has(key):continue
		var item:Dictionary=StudentEconomy.GOODS[key]
		if item["kind"]=="consume":choices.append(opt("Gunakan %s ×%d" % [item["name"],count],"use_"+key))
		else:contents.append("%s%s" % [item["name"]," (terpasang)" if decorations.get(key,false) else ""])
	if zone==assigned():choices.append(opt("Atur dekorasi kamar","decor"))
	choices.append(opt("Lemari pakaian","wardrobe"))
	choices.append(opt("Tutup","close"))
	dialog("Tas",("Perlengkapan: "+", ".join(contents) if not contents.is_empty() else "Belum ada perlengkapan.")+"
Barang konsumsi dapat digunakan kapan saja.",choices)

func use_item(key:String)->void:
	if int(inventory.get(key,0))<=0 or not StudentEconomy.GOODS.has(key):return
	var item:Dictionary=StudentEconomy.GOODS[key]
	if item["kind"]!="consume":return
	inventory[key]=int(inventory[key])-1
	advance_time(3)
	food=minf(100,food+float(item.get("food",0)));water=minf(100,water+float(item.get("water",0)))
	refresh();hud.show_toast(str(item["name"])+" digunakan");show_bag()

func show_decor()->void:
	if zone!=assigned():close_dialog();return
	var choices:Array=[]
	for key in StudentEconomy.DECOR:
		var item:Dictionary=StudentEconomy.GOODS[key]
		var installed:bool=bool(decorations.get(key,false))
		choices.append(opt(("Simpan " if installed else "Pasang ")+str(item["name"]),"place_"+key,int(inventory.get(key,0))<=0))
	choices.append(opt("Selesai","close"))
	dialog("Kamar kamu","Atur barang yang sudah dimiliki; dekorasi akan muncul di slot kamar dan tersimpan.",choices)

func toggle_decor(key:String)->void:
	if zone!=assigned() or key not in StudentEconomy.DECOR or int(inventory.get(key,0))<=0:return
	decorations[key]=not bool(decorations.get(key,false))
	neighborhood.apply_decor(assigned(),decorations)
	show_decor()

func meet_npc(id:String)->void:
	if id not in CastDesign.PEOPLE:return
	if not relations.has(id):relations[id]={"score":1,"day":day,"gain":0,"talks":0}

func add_relation(id:String,value:int)->void:
	meet_npc(id)
	if not relations.has(id):return
	var r:Dictionary=relations[id]
	if int(r["day"])!=day:r["day"]=day;r["gain"]=0
	var added:int=mini(maxi(value,0),maxi(0,12-int(r["gain"])))
	r["gain"]=int(r["gain"])+added
	r["score"]=mini(100,int(r["score"])+added)
	r["talks"]=int(r["talks"])+1
	relations[id]=r

func personal_line(id:String)->String:
	var lines:Array=CastDesign.CONVERSATIONS.get(id,["Senang bertemu. Bagaimana perjalananmu hari ini?","Kapan-kapan mampir lagi, ya."])
	var count:int=int(relations.get(id,{}).get("talks",0))
	var score:int=int(relations.get(id,{}).get("score",0))
	if score>=20 and CastDesign.FOLLOW_UPS.has(id) and count%2==0:
		return str(CastDesign.FOLLOW_UPS[id])
	return str(lines[count%lines.size()])

func show_project_board()->void:
	var w:int=SEMESTER.week(day)
	var choices:Array=[]
	var body:String="Orientasi dimulai hari 8. Setelah orientasi, pilih satu proyek opsional setiap minggu."
	if w>=0:
		body="Minggu %d · %s\n" % [w+1,SEMESTER.THEMES[w]]
		if SEMESTER.project_done(semester,w):
			body+="Proyek minggu ini sudah selesai: "+str(semester["projects"][str(w)])+"."
		elif stage<3:
			body+="Selesaikan pengenalan kos dahulu."
		else:
			body+="Pilih satu kontribusi proyek. 30 menit · energi -8. Tidak wajib."
			choices.append(opt(SEMESTER.project_title(w,"study")+" · akademik +15","project_study"))
			choices.append(opt(SEMESTER.project_title(w,"work")+" · honor Rp12.000","project_work"))
			choices.append(opt(SEMESTER.project_title(w,"social")+" · relasi Nara +8","project_social"))
	elif day>=SEMESTER.END_DAY:
		body="Semester pertama selesai. Hasil tercatat di jurnal semester."
	choices.append(opt("Jurnal semester","semester"))
	choices.append(opt("Tutup","close"))
	dialog("Papan proyek PKU",body,choices)

func complete_semester_project(track:String)->void:
	var w:int=SEMESTER.week(day)
	if zone!="campus" or stage<3 or w<0 or SEMESTER.project_done(semester,w) or track not in SEMESTER.TRACKS or energy<8 or not can_spend_time(30):
		close_dialog();hud.show_toast("Proyek belum bisa dikerjakan");return
	if not SEMESTER.complete_project(semester,day,track):return
	energy-=8
	if track=="study":academic_points+=15
	elif track=="work":cash+=12000
	elif track=="social":add_relation("nara",8)
	advance_time(30)
	refresh()
	dialog("Proyek selesai","Kontribusi "+str(SEMESTER.LABELS[track])+" tercatat di jurnal semester.",[opt("Tutup","close")])

func review_semester()->void:
	for w in range(SEMESTER.WEEKS):
		SEMESTER.review_week(semester,w,day)

func semester_event(track:String)->void:
	if SEMESTER.record(semester,day,track):
		hud.show_toast("Jurnal semester · "+str(SEMESTER.LABELS[track])+" tercatat")

func show_semester()->void:
	var w:int=SEMESTER.week(day)
	var body:String=""
	if day<SEMESTER.FIRST_DAY:
		body="Semester pertama dimulai pada hari 8. Minggu ini adalah masa persiapan."
	elif w>=0:
		var start:int=SEMESTER.FIRST_DAY+w*7
		var counts:Dictionary=SEMESTER.totals(semester,start,day)
		body="Minggu %d/8 · %s\nHari %d–%d\n\n" % [w+1,SEMESTER.THEMES[w],start,start+6]
		body+="Hari aktif: akademik %d · kerja %d · relasi %d\n" % [counts["study"],counts["work"],counts["social"]]
		body+="Satu aktivitas per kategori per hari tercatat. Proyek opsional tersedia di papan PKU.\n"+("Proyek minggu ini selesai." if SEMESTER.project_done(semester,w) else "Proyek minggu ini belum selesai.")
	else:
		body="Semester pertama selesai. Jejak perjalanan: "+str(semester.get("ending","seimbang"))+". Dunia tetap bisa dijelajahi."
	var choices:Array=[]
	for i in range(SEMESTER.WEEKS):
		if bool(semester["reviews"].get(str(i),false)):
			choices.append(opt("Ulasan minggu %d" % (i+1),"semester_week_"+str(i)))
	choices.append(opt("Kembali ke agenda","agenda"))
	dialog("Jurnal semester 1",body,choices)

func show_semester_week(w:int)->void:
	if w<0 or w>=SEMESTER.WEEKS or not bool(semester["reviews"].get(str(w),false)):
		show_semester();return
	var start:int=SEMESTER.FIRST_DAY+w*7
	var c:Dictionary=SEMESTER.totals(semester,start,start+6)
	dialog("Ulasan minggu %d" % (w+1),"Tema: "+SEMESTER.THEMES[w]+"\n\nHari aktif akademik: %d\nHari bekerja: %d\nHari bersosialisasi: %d" % [c["study"],c["work"],c["social"]],[opt("Kembali","semester")])

func sync_daily()->void:
	if int(daily_progress.get("day",0))!=day:
		daily_progress={"day":day}

func mark_daily(event:String)->void:
	sync_daily()
	if DAILY_LIFE.contains(day,event) and int(daily_progress.get(event,0))==0:
		daily_progress[event]=1
		hud.show_toast("Peluang harian selesai · cek Agenda")

func show_daily()->void:
	sync_daily()
	var lines:PackedStringArray=[]
	var choices:Array=[]
	for goal:Dictionary in DAILY_LIFE.daily(day):
		var key:String=str(goal["id"])
		var status:int=int(daily_progress.get(key,0))
		var state:String=str(["Belum","Selesai · ambil bonus","Bonus diterima"][status])
		lines.append(str(goal["title"])+" — "+state+"\n"+str(goal["hint"]))
		if status==1:choices.append(opt("Ambil bonus · "+str(goal["title"]),"daily_claim_"+key))
	choices.append(opt("Kembali ke agenda","agenda"))
	dialog("Peluang · Hari %d" % day,"Aktivitas opsional. Bonus Rp3.000 per peluang.\n\n"+"\n\n".join(lines),choices)

func claim_daily(key:String)->void:
	sync_daily()
	if DAILY_LIFE.contains(day,key) and int(daily_progress.get(key,0))==1:
		daily_progress[key]=2
		cash+=3000
		refresh()
		hud.show_toast("Bonus peluang +Rp3.000")
	show_daily()

func socialize(id:String)->void:
	if not npcs.has(id) or npc_zones[id]!=zone:
		close_dialog();return
	meet_npc(id);add_relation(id,8);advance_time(10);mark_daily("social");close_dialog()
	hud.show_toast(npcs[id].display_name+" · "+StudentLife.relation_level(int(relations[id]["score"])))

func show_relationships()->void:
	var options:Array=[]
	var discovered:int=0
	for id in CastDesign.PEOPLE:
		if relations.has(id) and npcs.has(id):
			discovered+=1
			var r:Dictionary=relations[id]
			options.append(opt("%s  ·  %s  %d/100" % [npcs[id].display_name,StudentLife.relation_level(int(r["score"])),int(r["score"])],"rel_"+id))
	options.append(opt("Tutup","close"))
	dialog("Jurnal Relasi","%d/%d kenalan
Kenalan bertambah melalui percakapan, bantuan, dan transaksi. Maksimum kenaikan 12 poin per orang per hari." % [discovered,CastDesign.PEOPLE.size()],options)

func show_relation_detail(id:String)->void:
	if not relations.has(id):show_relationships();return
	var r:Dictionary=relations[id]
	var d:Dictionary=CastDesign.PEOPLE[id]
	var left:int=12-int(r["gain"]) if int(r["day"])==day else 12
	var bar:String="■".repeat(int(r["score"])/10)+"□".repeat(10-int(r["score"])/10)
	dialog(npcs[id].display_name,str(d["bio"])+"

Relasi "+str(d["kind"])+" · "+StudentLife.relation_level(int(r["score"]))+"
"+bar+" "+str(r["score"])+"/100
Sisa peningkatan hari ini: "+str(left),[opt("Kembali ke jurnal","relations"),opt("Tutup","close")])

func show_clothes()->void:
	var options:Array=[]
	for key in StudentLife.CLOTHES:
		var item:Dictionary=StudentLife.CLOTHES[key]
		var owned:bool=bool(wardrobe.get(key,false))
		options.append(opt(str(item["name"])+(" · Dimiliki" if owned else " · Rp"+hud.money_text(item["price"])),"buycloth_"+key,owned or cash<int(item["price"])))
	options.append(opt("Ngobrol dengan Mbak Ayu","social_ayu"))
	options.append(opt("Lemari pakaian","wardrobe"))
	options.append(opt("Pamit","close"))
	dialog("Sela Sandang","Pilih pakaian yang cocok dengan gaya kamu. Setiap jenis memiliki bentuk dan detail berbeda, dan bisa dipakai kembali.",options)

func buy_clothing(key:String)->void:
	if not StudentLife.CLOTHES.has(key) or bool(wardrobe.get(key,false)):return
	var price:int=int(StudentLife.CLOTHES[key]["price"])
	if cash<price or minute<540 or minute>=1200:return
	cash-=price;wardrobe[key]=true;add_relation("ayu",3)
	advance_time(5)
	hud.show_toast("Pakaian dibeli · "+str(StudentLife.CLOTHES[key]["name"]))
	show_clothes()

func show_wardrobe()->void:
	var options:Array=[]
	for key in StudentLife.CLOTHES:
		if bool(wardrobe.get(key,false)):
			options.append(opt(str(StudentLife.CLOTHES[key]["name"])+(" · Dipakai" if profile["outfit"]==key else ""),"wear_"+key,profile["outfit"]==key))
	options.append(opt("Tutup","close"))
	dialog("Lemari pakaian","Pakaian yang dimiliki dapat dipakai tanpa biaya tambahan. Tampilan berubah langsung pada model karakter.",options)

func wear_clothing(key:String)->void:
	if not StudentLife.CLOTHES.has(key) or not bool(wardrobe.get(key,false)):return
	profile["outfit"]=key
	player.apply_profile(profile)
	hud.show_toast("Memakai "+str(StudentLife.CLOTHES[key]["name"]))
	show_wardrobe()

const STALLS:Dictionary={
	"kiosk":{"name":"Gorengan Ibu Sopi","item":"Pisang goreng","price":5000,"food":18,"water":0,"npc":"andi"},
	"coffee":{"name":"Kopi Uni","item":"Kopi susu","price":10000,"food":8,"water":18,"npc":"uni"},
	"fruit":{"name":"Buah Tono","item":"Buah potong","price":8000,"food":17,"water":23,"npc":"tono"},
	"bakso":{"name":"Bakso Eko","item":"Bakso satu mangkuk","price":12000,"food":40,"water":12,"npc":"eko"},
}

func show_stall(key:String)->void:
	var item:Dictionary=STALLS[key]
	var npc_id:String=item["npc"];meet_npc(npc_id)
	dialog(item["name"],str(item["item"])+" · Rp"+hud.money_text(item["price"])+"
Kenyang +"+str(item["food"])+" · Hidrasi +"+str(item["water"]),[opt("Beli dan konsumsi","stallbuy_"+key,cash<int(item["price"]) or minute<480 or minute>=1200),opt("Ngobrol · 10 menit","social_"+npc_id),opt("Pamit","close")])

func buy_stall(key:String)->void:
	if not STALLS.has(key):return
	var item:Dictionary=STALLS[key];var price:int=int(item["price"])
	if cash<price or minute<480 or minute>=1200:return
	cash-=price;advance_time(12);food=minf(100,food+float(item["food"]));water=minf(100,water+float(item["water"]))
	add_relation(str(item["npc"]),3);mark_daily("food");close_dialog();hud.show_toast(str(item["item"])+" dinikmati")

func start_quiz()->void:
	if zone!="campus" or academic_day==day or energy<10 or not can_spend_time(35):return
	quiz_index=0;quiz_correct=0;quiz_feedback.clear();quiz_option_order.clear();quiz_active=true;show_quiz()

func show_quiz()->void:
	var item:Dictionary=StudentLife.QUESTIONS[quiz_index]
	quiz_option_order.clear()
	for i in range(item["options"].size()):quiz_option_order.append(i)
	quiz_option_order.shuffle()
	var options:Array=[]
	for i in range(quiz_option_order.size()):options.append(opt(str(item["options"][quiz_option_order[i]]),"quiz_"+str(i)))
	dialog("Latihan PKU · %d/%d" % [quiz_index+1,StudentLife.QUESTIONS.size()],item["question"],options)

func answer_quiz(index:int)->void:
	if not quiz_active or zone!="campus" or index<0 or index>2:return
	var q:Dictionary=StudentLife.QUESTIONS[quiz_index]
	var selected:int=quiz_option_order[index]
	var correct:bool=selected==int(q["answer"])
	if correct:quiz_correct+=1
	quiz_feedback.append("%d. %s — %s" % [quiz_index+1,"Benar" if correct else "Belum tepat",q["explain"]])
	quiz_index+=1
	if quiz_index<StudentLife.QUESTIONS.size():show_quiz();return
	quiz_active=false
	last_quiz_score=roundi(float(quiz_correct)*100/StudentLife.QUESTIONS.size())
	academic_points+=quiz_correct*10;academic_count+=1;academic_day=day
	energy=maxi(0,energy-10);advance_time(35);add_relation("maya",8);mark_daily("study")
	dialog("Latihan selesai","Benar %d/%d · Skor %d/100
Poin akademik +%d. Latihan ini adalah persiapan, bukan nilai IPK final.

%s" % [quiz_correct,StudentLife.QUESTIONS.size(),last_quiz_score,quiz_correct*10,"
".join(quiz_feedback)],[opt("Ke agenda","agenda"),opt("Selesai","close")])

func expect(condition:bool,message:String)->bool:
	print(("[PASS] " if condition else "[FAIL] ")+message)
	return condition

func walk_to(target:Vector3,steps:int=360)->bool:
	for i in range(steps):
		var diff:=target-player.global_position
		var flat:=Vector2(diff.x,diff.z)
		if flat.length()<.24:
			player.external_move=Vector2.ZERO;return true
		player.external_move=flat.normalized()
		await get_tree().physics_frame
	player.external_move=Vector2.ZERO;return false

func self_test()->void:
	var ok:bool=true
	var ledger:Dictionary=SEMESTER.fresh()
	for w in range(SEMESTER.WEEKS):
		for track:String in SEMESTER.TRACKS:
			ok=expect(not SEMESTER.project_title(w,track).is_empty(),"weekly project title %d %s" % [w,track]) and ok
	ok=expect(SEMESTER.week(7)==-1 and SEMESTER.week(8)==0 and SEMESTER.week(63)==7 and SEMESTER.week(64)==-1,"semester calendar boundaries") and ok
	ok=expect(SEMESTER.record(ledger,8,"study") and not SEMESTER.record(ledger,8,"study") and SEMESTER.totals(ledger,8,14)["study"]==1,"daily activity counted once") and ok
	ok=expect(SEMESTER.complete_project(ledger,8,"work") and not SEMESTER.complete_project(ledger,9,"social") and SEMESTER.complete_project(ledger,15,"social"),"weekly project choices are exclusive") and ok
	ok=expect(not SEMESTER.review_week(ledger,0,14) and SEMESTER.review_week(ledger,0,15) and not SEMESTER.review_week(ledger,0,15),"weekly review only after week ends") and ok
	ok=expect(SEMESTER.clean(JSON.parse_string(JSON.stringify(ledger)))==ledger and SEMESTER.ending_for({"study":3,"work":1,"social":0})=="akademik","semester save roundtrip and ending") and ok
	ok=expect(DAILY_LIFE.daily(1).size()==2 and DAILY_LIFE.contains(1,"social") and DAILY_LIFE.contains(1,"study") and not DAILY_LIFE.contains(1,"work") and DAILY_LIFE.contains(4,"work"),"rotating optional daily opportunities") and ok
	ok=expect(neighborhood.marks.has("district_guide"),"district guide") and ok
	ok=expect(target_label("district_guide")=="Baca peta Babakan" and target_label("counter_warteg")=="Lihat layanan toko","interaction prompts are labels only") and ok
	for counter:String in ["counter_warteg","counter_warung","counter_electronics","counter_alfamada","counter_indoapril","counter_fashion"]:
		ok=expect(neighborhood.marks.has(counter),"walk-in service "+counter) and ok
	ok=expect(neighborhood.marks.has("water_station") and neighborhood.marks.has("courtyard_rest"),"courtyard interaction anchors") and ok
	await get_tree().physics_frame
	ok=expect(npcs.size()==19 and neighborhood.traffic.size()==8 and player.visual.pivots.size()>=10,"nineteen residents/vendors/lecturers, eight animated traffic actors, 3D character pivots") and ok
	creator.open(DEFAULT_PROFILE);await get_tree().process_frame
	creator.gender_opt.select(0);creator.field.text="Bilal";creator.hair_opt.select(1);creator.shirt_opt.select(2);creator.face_opt.select(7);creator.update_preview()
	ok=expect(creator.is_open() and creator.actor.pivots.size()>=10 and creator.assignment.text.contains("Putra"),"live character creator male preview") and ok
	await get_tree().process_frame
	await get_tree().process_frame
	var c_rect:Rect2=creator.card.get_global_rect()
	var viewport_size:Vector2=get_viewport().get_visible_rect().size
	ok=expect(c_rect.position.x>=0 and c_rect.position.y>=0 and c_rect.end.x<=viewport_size.x+1 and c_rect.end.y<=viewport_size.y+1,"creator controls fit landscape viewport") and ok
	var audit:Dictionary=creator.actor.style_audit()
	ok=expect(creator.actor.face_variant==7,"selected face variant applied to preview") and ok
	for portrait:String in ["chaca","nara","reza","nisa","maya","dika","sela","arga","fikri","ratna","alim","bimo","ayu","andi","uni","tono","eko","rina","galih"]:
		ok=expect(ResourceLoader.exists("res://assets/portraits/"+portrait+".svg"),"portrait "+portrait) and ok
	ok=expect(audit["hair_count"]==1 and audit["selected"]=="HairWave" and int(audit["overrides"])>0,"actual hairstyle visibility and customizable material overrides") and ok
	var chaca_visual:ActorVisual=npcs["chaca"].visual
	ok=expect(creator.actor.face.has("HeadSkin") and creator.actor.face["HeadSkin"].mesh is ArrayMesh,"preview uses sculpted head geometry") and ok
	ok=expect(chaca_visual.pivots.has("HeadPivot") and chaca_visual.pivots["HeadPivot"].get_child_count()>10,"Chaca head and finishing geometry attached") and ok
	ok=expect(is_instance_valid(chaca_visual.model) and chaca_visual.pivots.has("TorsoPivot"),"Chaca model and costume attachment anchor") and ok
	chaca_visual.set_social_pose("greet")
	ok=expect(chaca_visual.social_pose=="greet","NPC greeting pose can be activated") and ok
	chaca_visual.set_social_pose("none")
	var normals:int=0
	for item in neighborhood.materials.values():
		if item.normal_enabled:normals+=1
	ok=expect(normals>0 and neighborhood.walkers.size()==4,"textured surfaces use normals and public pedestrians are present") and ok
	creator._accept();close_dialog()
	ok=expect(profile["name"]=="Bilal" and profile["hair"]==1 and profile.get("face",0)==7 and assigned()=="male" and zone=="outside","character acceptance stores custom appearance and gender") and ok
	var porch:bool=await walk_to(Vector3(-3.25,0,13.7))
	var street_reached:bool=await walk_to(Vector3(-3.25,0,4.55))
	var owner_reached:bool=await walk_to(Vector3(-4.92,0,4.55))
	ok=expect(porch and street_reached and owner_reached and nearest_target()=="chaca","walk through dense kos courtyard to Ibu Chaca") and ok
	interact("chaca");hud.dialog_buttons.get_child(0).pressed.emit()
	ok=expect(stage==1 and can_enter("male") and not can_enter("female"),"key grants access only to selected building") and ok
	try_enter("female")
	ok=expect(zone=="outside" and hud.is_open(),"wrong building access denied") and ok
	close_dialog();try_enter("male")
	ok=expect(zone=="male" and npcs["dika"].visible and npcs["reza"].visible and not npcs["nisa"].visible,"male dorm populated by male roommates") and ok
	var room_reached:bool=await walk_to(Vector3(44.6,0,2.6))
	var suitcase_reached:bool=await walk_to(Vector3(43.3,0,3.35))
	ok=expect(room_reached and suitcase_reached and nearest_target()=="suitcase_male","physical route through hallway to assigned male room") and ok
	interact("suitcase_male")
	ok=expect(carrying and is_instance_valid(player.carry_prop) and player.carry_prop.get_parent()==player.visual.pivots["PivotForearmR"] and not neighborhood.source_books["male"].visible and stage==1,"book transfers from suitcase to animated forearm") and ok
	player.apply_profile(profile)
	ok=expect(player.holding_book and player.carry_prop.get_parent()==player.visual.pivots["PivotForearmR"],"book remains attached when character model is refreshed") and ok
	var desk_reached:bool=await walk_to(Vector3(43.25,0,2.4))
	interact("desk_male")
	ok=expect(desk_reached and not carrying and neighborhood.books["male"].visible and stage==2 and minute==500,"walk to desk, place book and progress tutorial") and ok
	handle_action("agenda");close_dialog()
	interact("dika");hud.dialog_buttons.get_child(0).pressed.emit()
	ok=expect(int(roommate_memory.get("dika",0))==1,"same-building roommate conversation memory") and ok
	interact("exit_male")
	ok=expect(zone=="outside" and neighborhood.roots["outside"].visible,"exit to shared compound") and ok
	player.global_position=Vector3(3.1,.13,4.15)
	interact("ratna");handle_action("meal_menu")
	cart={"rice":1,"chicken":1};checkout_cart()
	ok=expect(stage==4 and cash==338000 and visits==1,"meal and economy retained") and ok
	handle_action("work_start");handle_action("order_ready");handle_action("order1");handle_action("order_ready");handle_action("order2");handle_action("order_ready");handle_action("order0")
	ok=expect(cash==373000 and work_correct==3 and work_day==1,"part-time wage survives refinement") and ok
	close_dialog()
	var tv:Node3D=neighborhood.traffic[0]["node"]
	var oldz:float=tv.position.z
	neighborhood.update_traffic(.6,minute,Vector3(8,0,0),true)
	ok=expect(not is_equal_approx(tv.position.z,oldz),"motorbike traffic advances down lane") and ok
	var temp:="user://p3_self_test.json"
	ok=expect(save_game(temp),"save core tutorial state") and ok
	profile=DEFAULT_PROFILE.duplicate(true);cash=1;roommate_memory.clear()
	ok=expect(load_game(temp) and cash==373000 and profile["name"]=="Bilal" and profile["hair"]==1 and roommate_memory.has("dika"),"load restores appearance, dorm path and memory") and ok
	creator.open(DEFAULT_PROFILE);creator.gender_opt.select(1);creator.hair_opt.select(2);creator.field.text="Sari";creator.update_preview()
	ok=expect(creator.assignment.text.contains("Putri"),"female character creator changes dorm assignment") and ok
	creator._accept();close_dialog();handle_action("key");try_enter("male")
	ok=expect(zone=="outside" and not can_enter("male"),"female player denied male residence") and ok
	close_dialog();try_enter("female")
	ok=expect(zone=="female" and npcs["nisa"].visible and npcs["sela"].visible and not npcs["dika"].visible,"female dorm populated by female roommates") and ok
	interact("nisa");hud.dialog_buttons.get_child(0).pressed.emit()
	ok=expect(roommate_memory.has("nisa") and not roommate_memory.has("dika"),"new route retains correct resident memory") and ok
	stage=4;handle_action("sleep")
	ok=expect(day==2 and zone=="female" and minute==420 and stage==5 and energy==100,"sleep at female dorm and auto-save") and ok
	close_dialog();profile=DEFAULT_PROFILE.duplicate(true)
	set_zone("outside",Vector3(0,.13,15))
	var before:Vector3=player.global_position
	player.external_move=Vector2(0,-1)
	for i in range(30):await get_tree().physics_frame
	player.external_move=Vector2.ZERO
	ok=expect(player.global_position.distance_to(before)>.3 and player.global_position.y>-.5,"smoothed movement and floor collision") and ok
	hud.set_mobile(true)
	var touch:=InputEventScreenTouch.new();touch.index=3;touch.pressed=true
	var screen:Vector2=get_viewport().get_visible_rect().size
	touch.position=Vector2(screen.x*.15,screen.y*.75)
	player._unhandled_input(touch)
	var drag:=InputEventScreenDrag.new();drag.index=3;drag.position=touch.position+Vector2(35,-30);drag.relative=Vector2(35,-30)
	player._unhandled_input(drag)
	ok=expect(player.stick.length()>.1 and hud.joystick_hint.visible,"synthetic mobile touch movement") and ok
	touch.pressed=false;player._unhandled_input(touch)
	ok=expect(player.stick==Vector2.ZERO,"touch release clears input") and ok
	# Critical recovery: sleep advances the day without skipping tutorial stages.
	for tutorial_stage in [1,2,3]:
		new_game();stage=tutorial_stage;minute=1439;try_enter(assigned());handle_action("sleep")
		ok=expect(day==2 and stage==tutorial_stage and minute==420,"sleep preserves unfinished tutorial stage %d" % tutorial_stage) and ok
		close_dialog()
	# Emergency meal is only offered below the minimum meal price; it advances stage 3 once.
	new_game();stage=3;minute=1439;cash=0;food=10;water=8
	handle_action("emergency_meal")
	ok=expect(stage==4 and cash==0 and food>=65 and water>=55 and visits==1,"stage-three emergency meal recovers a zero-cash player after warteg closing") and ok
	# Consequence regressions: midnight rest cannot grant free energy, and zero correct orders earn no wage.
	minute=1430;energy=0;handle_action("rest")
	ok=expect(energy==0 and minute==1430,"rest cannot exploit the 23:59 clock cap") and ok
	minute=600;var wage_before:int=cash;work_correct=0;finish_work()
	ok=expect(cash==wage_before,"incorrect shift orders do not receive a guaranteed base wage") and ok
	close_dialog()
	# Balanced-budget recovery: after tutorial, a broke player can sleep and qualify for the next shift.
	new_game();stage=4;cash=0;food=0;water=0;minute=1439;try_enter(assigned());handle_action("sleep")
	ok=expect(day==2 and food==15 and water==15 and energy==100 and can_work(),"zero-cash player can recover overnight and access the next work shift") and ok
	close_dialog()
	# P2 functional checks, including transaction validation and persistent room customization.
	hud.set_mobile(false)
	profile=DEFAULT_PROFILE.duplicate(true);new_game();stage=3
	var start_food:float=food
	var start_water:float=water
	advance_time(120)
	ok=expect(food<start_food and water<start_water and water<food,"hunger and hydration independently decay with time") and ok
	food=25;water=25;cash=350000;minute=600
	var plain:Dictionary=StudentEconomy.total({"rice":1},StudentEconomy.FOOD)
	var full:Dictionary=StudentEconomy.total({"rice":1,"chicken":1,"tempe":1,"tea":1},StudentEconomy.FOOD)
	ok=expect(full["food"]>plain["food"] and full["price"]>plain["price"] and full["water"]>plain["water"],"variable meal price and satiety with individual sides and drinks") and ok
	open_cart("meal");handle_action("cart_add_chicken");handle_action("cart_add_tempe");handle_action("cart_add_tea")
	await get_tree().process_frame
	await get_tree().process_frame
	var dialog_rect:Rect2=hud.dialog_panel.get_global_rect()
	ok=expect(dialog_rect.position.y>=0 and dialog_rect.end.y<=get_viewport().get_visible_rect().size.y+1 and hud.dialog_scroll.get_v_scroll_bar().max_value>hud.dialog_scroll.get_v_scroll_bar().page,"scrollable shopping dialog fits landscape viewport") and ok
	checkout_cart()
	ok=expect(cash==350000-int(full["price"]) and stage==4 and food>70 and water>45,"meal checkout deducts exact price and restores both needs") and ok
	var before_cart:int=cash
	open_cart("madura");handle_action("cart_add_water");handle_action("cart_add_water");handle_action("cart_add_poster");checkout_cart()
	ok=expect(cash==before_cart-20000 and int(inventory.get("water",0))==2 and inventory.get("poster",0)==1,"Madura multi-item quantities enter persistent bag") and ok
	var before_drink:float=water
	handle_action("use_water");close_dialog()
	ok=expect(int(inventory["water"])==1 and water>before_drink,"consumable is used from bag and raises hydration") and ok
	before_cart=cash
	open_cart("electronics");handle_action("cart_add_lamp");handle_action("cart_add_fan");checkout_cart()
	ok=expect(cash==before_cart-130000 and int(inventory.get("lamp",0))==1 and int(inventory.get("fan",0))==1,"electronics purchases") and ok
	before_cart=cash
	open_cart("electronics");handle_action("cart_add_lamp")
	ok=expect(cart.is_empty() and cash==before_cart,"duplicate owned decor cannot be purchased") and ok
	cart={"clock":1};var saved_cash:int=cash;cash=1;checkout_cart()
	ok=expect(cash==1 and not inventory.has("clock"),"insufficient funds does not alter inventory or cash") and ok
	cash=saved_cash;close_dialog();try_enter("male");show_decor()
	handle_action("place_lamp");handle_action("place_poster");close_dialog()
	ok=expect(neighborhood.decor_nodes["male"]["lamp"].visible and neighborhood.decor_nodes["male"]["poster"].visible and not neighborhood.decor_nodes["female"]["lamp"].visible,"room decoration placement isolated to assigned building") and ok
	ok=expect(save_game(temp),"save P3 with needs, bag and decoration") and ok
	food=1;water=1;inventory.clear();decorations.clear();neighborhood.apply_decor("male",decorations)
	ok=expect(load_game(temp) and inventory.get("lamp",0)==1 and neighborhood.decor_nodes["male"]["lamp"].visible and food>1 and water>1,"restore needs, purchases and installed room decor") and ok
	handle_action("place_lamp");close_dialog()
	ok=expect(not neighborhood.decor_nodes["male"]["lamp"].visible and inventory.get("lamp",0)==1,"remove and retain purchased decoration") and ok
	var faces:Dictionary={}
	var names_ok:bool=true
	for n in npcs.values():
		faces[n.visual.face_variant]=true
		names_ok=names_ok and n.label.text==n.display_name and n.nameplate.get_child_count()==2
	ok=expect(faces.size()==19 and names_ok,"nineteen facial presets and backed name-only NPC labels") and ok
	water=10;refresh();player.visual.update_expression(.2)
	ok=expect(player.visual.mood=="thirsty" and player.need_speed<1.0,"low hydration changes expression and movement speed") and ok
	var resident:LocalNPC=npcs["reza"]
	resident.update_schedule(900,true);resident.update_schedule(1140)
	ok=expect(resident.route.size()>=1 and absf(resident.target.x-Neighborhood.MALE_CENTER)<.1,"NPC cross-room routine uses corridor waypoints") and ok
	await get_tree().physics_frame
	var center:=Vector3(Neighborhood.MALE_CENTER,1.9,0)
	var ray:=PhysicsRayQueryParameters3D.create(center,center+Vector3(0,2.5,0))
	var roof_hit:Dictionary=get_world_3d().direct_space_state.intersect_ray(ray)
	ok=expect(not roof_hit.is_empty() and roof_hit["position"].y>2.5,"dorm has solid roof above hallway") and ok
	ok=expect(neighborhood.static_batched>0 and neighborhood.static_batches<neighborhood.static_batched,"static meshes grouped into fewer render instances") and ok
	# P3 systems, with actual physical reach and collision checks.
	ok=expect(npcs["chaca"].visual.current_profile.get("hero",false) and npcs["chaca"].visual.garment_key=="blouse" and npcs["chaca"].visual.visible_garment_groups>=3 and npcs["reza"].visual.garment_key=="flannel","dedicated Chaca model and modular character garments") and ok
	ok=expect(neighborhood.named_buildings.size()>=8 and neighborhood.shop_signs.has("INDOAPRIL") and neighborhood.shop_signs.has("ALFAMADA") and neighborhood.vendor_row.size()==4 and is_equal_approx(neighborhood.vendor_row[0].distance_to(neighborhood.vendor_row[1]),2.5),"unique retail signs and contiguous four-vendor street") and ok
	set_zone("outside",Vector3(-4.05,.13,9))
	var wall_reached:bool=await walk_to(Vector3(-10.55,0,9),130)
	ok=expect(not wall_reached and player.global_position.x>-8.0,"solid building blocks character traversal") and ok
	set_zone("outside",Vector3(-3.25,.13,-29.7))
	var gate_reached:bool=await walk_to(Vector3(-4.1,0,-33.0),160)
	ok=expect(gate_reached and nearest_target()=="campus_gate","walk to campus gate using widened path") and ok
	interact("campus_gate")
	ok=expect(zone=="campus" and npcs["maya"].visible and not npcs["chaca"].visible,"campus preview has its own academic cast") and ok
	energy=80;food=75;water=75;minute=610
	for n in npcs.values():n.update_schedule(minute,true)
	var campus_walk:bool=await walk_to(Vector3(98.5,0,-2.25),360)
	print("CAMPUS_ROUTE_AUDIT: reached=",campus_walk," player=",player.global_position," lecturer=",npcs["maya"].global_position," target=",nearest_target())
	ok=expect(campus_walk and nearest_target()=="maya","physical route from campus arrival to lecturer") and ok
	interact("maya");handle_action("quiz_start")
	for qi in range(StudentLife.QUESTIONS.size()):
		var correct_choice:int=quiz_option_order.find(int(StudentLife.QUESTIONS[quiz_index]["answer"]))
		handle_action("quiz_"+str(correct_choice))
	ok=expect(academic_points==90 and academic_count==1 and last_quiz_score==100 and academic_day==day and energy==70,"academic quiz changes persistent score and energy") and ok
	handle_action("quiz_start")
	ok=expect(not quiz_active and academic_count==1,"academic activity cannot be repeated same day") and ok
	close_dialog();interact("campus_exit");minute=630
	ok=expect(zone=="outside","return from campus to street") and ok
	cash=350000;var initial_cash:int=cash
	interact("clothing");handle_action("buycloth_flannel");handle_action("wear_flannel")
	ok=expect(cash==initial_cash-65000 and wardrobe.get("flannel",false) and profile["outfit"]=="flannel" and player.visual.garment_key=="flannel" and player.visual.visible_garment_groups>=3,"purchase and equip flannel changes real model geometry") and ok
	handle_action("buycloth_flannel");handle_action("wear_blazer")
	ok=expect(cash==initial_cash-65000 and profile["outfit"]=="flannel","duplicate purchases and unowned outfits rejected") and ok
	close_dialog();interact("indoapril");handle_action("cart_add_milk");checkout_cart()
	ok=expect(cash==initial_cash-72000 and inventory.get("milk",0)==1,"minimarket products enter inventory") and ok
	food=25;water=25;interact("fruit");handle_action("stallbuy_fruit")
	ok=expect(cash==initial_cash-80000 and food>30 and water>30 and relations.has("tono"),"hawker purchase restores needs and builds relationship") and ok
	meet_npc("chaca");add_relation("chaca",50);var capped:int=relations["chaca"]["score"];add_relation("chaca",50)
	handle_action("relations");handle_action("rel_chaca")
	ok=expect(relations["chaca"]["score"]==capped and hud.dialog_title.text=="Ibu Chaca" and hud.dialog_text.text.contains("Relasi") and hud.dialog_text.get_theme_font_size("font_size")>=25,"daily relationship cap, biography and readable journal") and ok
	close_dialog()
	ok=expect(save_game(temp),"save P3 wardrobe, academic history and journal") and ok
	profile["outfit"]="tee";wardrobe.clear();academic_points=0;relations.clear()
	ok=expect(load_game(temp) and profile["outfit"]=="flannel" and wardrobe.get("flannel",false) and academic_points==90 and relations.has("chaca"),"reload P3 wardrobe, academic history and journal") and ok
	atmosphere.update(2,1,950,player.global_position,true,false)
	ok=expect(atmosphere.current_weather=="rain" and atmosphere.rain.emitting,"deterministic afternoon rain and local particles") and ok
	atmosphere.update(2,1,950,player.global_position,false,true)
	ok=expect(not atmosphere.rain.emitting and atmosphere.rain.amount==40,"rain stays outdoors and economy mode reduces particles") and ok
	creator.open(DEFAULT_PROFILE);creator.budget_opt.select(0);creator._accept();close_dialog()
	ok=expect(cash==180000 and weekly_allowance==180000 and energy==80 and food==75,"creator budget is a spending scenario, not attribute penalty") and ok
	stage=4;day=7;try_enter("male");handle_action("sleep")
	ok=expect(day==8 and cash==360000 and energy==100,"weekly spending envelope replenishes on day eight") and ok
	close_dialog();set_zone("outside",neighborhood.spawn_at("outside"))
	low_detail=true;apply_graphics()
	neighborhood.update_traffic(.1,600,Vector3(15,0,0),true)
	var visible_bikes:int=0
	for item in neighborhood.traffic:
		if item["node"].visible:visible_bikes+=1
	ok=expect(not sun.shadow_enabled and Engine.max_fps==30 and visible_bikes==4,"mobile economy graphics mode limits traffic, shadows and FPS cap") and ok
	low_detail=false;apply_graphics()
	var legacy:="user://p2_legacy_test.json"
	var legacy_file:=FileAccess.open(legacy,FileAccess.WRITE)
	legacy_file.store_string(JSON.stringify({"version":2,"profile":DEFAULT_PROFILE,"cash":12345,"day":2,"stage":4,"zone":"male"}))
	legacy_file.close()
	ok=expect(load_game(legacy) and cash==12345 and food==75 and water==75 and inventory.is_empty(),"legacy P1 save migration defaults new stats without losing cash") and ok
	DirAccess.remove_absolute(ProjectSettings.globalize_path(legacy))
	# Save integrity regressions: JSON numbers, backup fallback, and loaded-game lifecycle.
	ok=expect(SAVE_MANAGER.validate({"version":4.0}) and not SAVE_MANAGER.validate({"version":4.5}) and not SAVE_MANAGER.validate({"version":5}),"JSON numeric versions accepted without accepting fractional or future versions") and ok
	var integrity:="user://p0_integrity_test.json"
	ok=expect(save_game(integrity) and save_game(integrity),"write primary and backup") and ok
	var corrupt:=FileAccess.open(integrity,FileAccess.WRITE)
	corrupt.store_string("{broken");corrupt.close()
	game_started=false
	ok=expect(load_game(integrity) and game_started,"corrupt primary falls back to backup and resumes autosave lifecycle") and ok
	ok=expect(save_game(integrity) and SAVE_MANAGER.read_first_valid([integrity+".bak"])["ok"],"saving over corrupt primary preserves valid backup") and ok
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(integrity+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(integrity+suffix))
	# Optional errand: progress survives a save and cannot be claimed twice.
	stage=5;chaca_errand=0;minute=600
	set_zone("outside",neighborhood.spawn_at("outside"))
	handle_action("errand_offer")
	ok=expect(chaca_errand==1,"Chaca errand accepted") and ok
	handle_action("errand_note")
	ok=expect(chaca_errand==1,"cannot collect campus note outside campus") and ok
	set_zone("campus",neighborhood.spawn_at("campus"))
	handle_action("errand_note")
	ok=expect(chaca_errand==2,"campus note collected") and ok
	ok=expect(save_game(temp),"save active errand") and ok
	chaca_errand=0
	ok=expect(load_game(temp) and chaca_errand==2,"active errand restored") and ok
	set_zone("outside",neighborhood.spawn_at("outside"))
	handle_action("errand_return")
	ok=expect(chaca_errand==3,"errand completed") and ok
	handle_action("errand_return")
	ok=expect(chaca_errand==3,"completed errand cannot be repeated") and ok
	print("STATIC_BATCH_AUDIT: %d boxes → %d groups" % [neighborhood.static_batched,neighborhood.static_batches])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
	print("SELF_TEST_RESULT: "+("PASS" if ok else "FAIL"))
	get_tree().quit(0 if ok else 1)
