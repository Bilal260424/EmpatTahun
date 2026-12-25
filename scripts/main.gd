extends Node3D

const SAVE_PATH:="user://empat_tahun_p1.json"
const MENU_ITEMS:Array[String]=["Nasi ayam","Nasi telur","Nasi sayur"]
const DEFAULT_PROFILE:Dictionary={"name":"Mahasiswa","gender":"male","skin":1,"hair":0,"hair_color":0,"shirt":0}
var neighborhood:Neighborhood
var player:StudentPlayer
var hud:GameHUD
var creator:CharacterCreator
var sun:DirectionalLight3D
var environment:Environment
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

func _ready() -> void:
	lighting()
	neighborhood=Neighborhood.new()
	add_child(neighborhood)
	neighborhood.build()
	player=StudentPlayer.new()
	player.position=neighborhood.spawn_at("outside")
	add_child(player)
	player.apply_profile(profile)
	spawn_npcs()
	hud=GameHUD.new()
	add_child(hud)
	hud.action.connect(handle_action)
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
	spawn("chaca","Ibu Chaca","Pemilik Kos Bone",Color("#966f5e"),[
		schedule(0,Vector3(-4.7,0,4.4),"Di area bersama"),
		schedule(720,Vector3(-4.9,0,5.1),"Mengurus kos"),
		schedule(1020,Vector3(-4.7,0,4.4),"Menjaga halaman")
	],"outside","female",1,Color("#aa7459"))
	spawn("ratna","Bu Ratna","Pemilik warteg",Color("#b46e56"),[
		schedule(0,Vector3(3.10,0,4.1),"Persiapan"),
		schedule(420,Vector3(3.12,0,4.1),"Melayani"),
		schedule(720,Vector3(3.42,0,4.25),"Jam makan siang"),
		schedule(960,Vector3(3.12,0,4.1),"Menjaga warteg"),
		schedule(1230,Vector3(3.48,0,4.7),"Beres-beres")
	],"outside","female",0)
	spawn("alim","Pak Alim","Penjaga warung",Color("#718b69"),[
		schedule(0,Vector3(3.12,0,-4.0),"Menjaga warung"),
		schedule(660,Vector3(3.52,0,-4.0),"Menata stok"),
		schedule(900,Vector3(3.12,0,-4.0),"Melayani")
	],"outside","male",0,Color("#a77454"))
	spawn("nara","Nara","Mahasiswa baru",Color("#897f9c"),[
		schedule(0,Vector3(-3.04,0,12.5),"Di sekitar kos"),
		schedule(540,Vector3(-3.04,0,1.0),"Eksplorasi"),
		schedule(750,Vector3(-3.04,0,-11.1),"Mencari jajanan"),
		schedule(1020,Vector3(-3.04,0,5.8),"Pulang")
	],"outside","female",2,Color("#cb9677"))
	# Residents stay in their designated building; both buildings are populated.
	spawn_resident("dika","Dika","male",Color("#7c8863"),0,0)
	spawn_resident("reza","Reza","male",Color("#616f8d"),1,1)
	spawn_resident("nisa","Nisa","female",Color("#a67e83"),2,0)
	spawn_resident("sela","Sela","female",Color("#84968b"),1,1)

func spawn_resident(id:String,name_text:String,gender:String,color:Color,hair:int,index:int) -> void:
	var x:float=Neighborhood.MALE_CENTER if gender=="male" else Neighborhood.FEMALE_CENTER
	var routine:Array
	if index==0:
		routine=[schedule(0,Vector3(x,0,1.0),"Di lorong"),schedule(600,Vector3(x,0,-2.5),"Bersiap kuliah"),schedule(900,Vector3(x,0,2.45),"Bersantai"),schedule(1140,Vector3(x+2.6,0,2.45),"Di ruang bersama")]
	else:
		routine=[schedule(0,Vector3(x+2.5,0,2.45),"Di ruang bersama"),schedule(660,Vector3(x+.2,0,2.45),"Mengambil barang"),schedule(900,Vector3(x,0,-1.8),"Di lorong"),schedule(1140,Vector3(x+2.6,0,2.45),"Bersantai")]
	spawn(id,name_text,"Teman satu gedung",color,routine,gender,gender,hair,Color("#bc8969") if index==0 else Color("#a97252"))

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
		n.label.visible=n.visible and n.global_position.distance_to(player.global_position)<4.4 and not creator.is_open()
	var daylight:float=clampf(sin((float(minute)-360.0)/780.0*PI),0.0,1.0)
	sun.light_energy=lerpf(.22,1.22,daylight)
	environment.ambient_light_energy=lerpf(.37,.66,daylight)
	environment.background_color=Color("#66787e").lerp(Color("#a9c5c4"),daylight)

func _unhandled_key_input(event:InputEvent)->void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_E:
				if not pause_active():handle_action("interact")
			KEY_M:
				if not pause_active():handle_action("agenda")
			KEY_ESCAPE:
				if creator.is_open():creator.close();title_screen()
				elif hud.is_open():close_dialog()
				else:handle_action("menu")
			KEY_T:hud.set_mobile(not hud.mobile_mode)

func advance_time(amount:int)->void:
	var prev:int=minute
	minute=mini(1439,minute+maxi(amount,0))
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
		_:return "Prolog selesai. Jelajahi kawasan Kos Bone."

func refresh()->void:
	if is_instance_valid(hud):hud.update_values(day,minute,cash,energy,quest_text())

func set_zone(id:String,at:Vector3)->void:
	zone=id
	neighborhood.set_zone(id)
	for nid in npcs:
		npcs[nid].visible=npc_zones[nid]==id
	player.teleport(at)
	nearby=""
	if is_instance_valid(hud):hud.set_prompt("")

func nearest_target()->String:
	var best:float=1.90
	var which:String=""
	for id in npcs:
		if npc_zones[id]!=zone:continue
		var d:float=player.global_position.distance_to(npcs[id].global_position)
		if d<best:best=d;which=str(id)
	for id in neighborhood.marks:
		var at:Vector3=neighborhood.marks[id]
		var d:float=player.global_position.distance_to(at)
		if d<best:best=d;which=str(id)
	return which

func target_label(id:String)->String:
	if npcs.has(id):return "Bicara dengan "+npcs[id].display_name
	if id.begins_with("entry_"):return "Masuk Gedung Putra" if id=="entry_male" else "Masuk Gedung Putri"
	if id.begins_with("exit_"):return "Keluar ke halaman kos"
	if id.begins_with("suitcase_"):return "Ambil buku dari koper" if stage==1 and not carrying else "Periksa koper"
	if id.begins_with("bed_"):return "Gunakan tempat tidur"
	if id.begins_with("desk_"):return "Letakkan buku di meja" if carrying else "Belajar di meja"
	if id.begins_with("lounge_"):return "Bersantai di ruang bersama"
	if id=="kiosk":return "Lihat jajanan kios"
	return ""

func dialog(title_text:String,body:String,choices:Array)->void:
	player.locked=true
	player.reset_touch()
	hud.show_dialog(title_text,body,choices)

func close_dialog()->void:
	hud.hide_dialog()
	player.locked=creator.is_open()
	player.reset_touch()
	refresh()

func title_screen()->void:
	var choices:Array=[opt("Buat karakter & mulai","start")]
	if FileAccess.file_exists(SAVE_PATH):choices.append(opt("Lanjutkan permainan","load"))
	dialog("EMPAT TAHUN","HARI 1 · H-7 Orientasi Mahasiswa Baru\n\nSebuah perjalanan baru dimulai di Buitenzorg. Buat karakter, temui Ibu Chaca, dan kenali penghuni Kos Bone.",choices)

func accept_character(value:Dictionary)->void:
	profile=normalize_profile(value)
	new_game(false)
	dialog("Selamat datang, "+str(profile["name"]),"Kamu tinggal di Kos Bone, "+building_name()+". Dalam kompleks yang sama ada gedung putra dan putri, dengan halaman bersama.\n\nTemui Ibu Chaca untuk menerima akses gedung dan kamar.",[opt("Mulai","close")])

func normalize_profile(value:Dictionary)->Dictionary:
	return {"name":str(value.get("name","Mahasiswa")).substr(0,24),"gender":"female" if str(value.get("gender","male"))=="female" else "male","skin":clampi(int(value.get("skin",1)),0,3),"hair":clampi(int(value.get("hair",0)),0,2),"hair_color":clampi(int(value.get("hair_color",0)),0,2),"shirt":clampi(int(value.get("shirt",0)),0,4)}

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
	if id.begins_with("entry_"):try_enter(id.trim_prefix("entry_"));return
	if id.begins_with("exit_"):
		if zone==assigned():
			close_dialog();set_zone("outside",neighborhood.exit_at(zone))
		return
	if id.begins_with("suitcase_"):
		if stage==1 and zone==assigned() and not carrying:
			carrying=true
			player.set_carrying(true)
			advance_time(5)
			hud.show_toast("Buku diambil. Bawa ke meja kamar.")
		elif carrying:hud.show_toast("Buku sedang kamu bawa.")
		else:dialog("Koper","Barangmu sudah tertata.",[opt("Tutup","close")])
		return
	if id.begins_with("bed_"):
		if stage<4:dialog("Tempat tidur","Selesaikan agenda awal dahulu.",[opt("Baik","close")])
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
	if id.begins_with("lounge_"):
		dialog("Ruang bersama","Ruang santai penghuni kos. Duduk sebentar atau kenalan dengan teman satu gedung.",[opt("Istirahat · 15 menit","rest"),opt("Kembali","close")])
		return
	if npc_zones.get(id,"") in ["male","female"]:
		var n:LocalNPC=npcs[id]
		var count:int=int(roommate_memory.get(id,0))
		var line:String="Hai, kamu anak baru juga? Aku "+n.display_name+". Nanti kalau butuh bantuan atau mau bareng cari makan, bilang aja."
		if count>0:line="Eh, "+str(profile["name"])+", gimana kamar barumu? Nanti kita ngobrol lagi di ruang bersama, ya."
		if count>2:line="Kamu mulai betah, ya? Besok coba kita bareng cari makan kalau jadwalnya cocok."
		dialog(n.display_name,line,[opt("Ngobrol · 10 menit","roommate_"+id),opt("Sampai nanti","close")])
		return
	match id:
		"chaca":
			if stage==0:dialog("Ibu Chaca","Selamat datang di Kos Bone, "+str(profile["name"])+". Kamarmu ada di "+building_name()+". Gedung putra dan putri berdampingan, tapi kamarnya terpisah. Kenalan juga sama penghuni lain, ya. Kalau lapar, ada warteg di seberang jalan.",[opt("Terima kunci kamar","key"),opt("Nanti, Bu","close")])
			else:dialog("Ibu Chaca","Sudah betah? Ruang bersama boleh dipakai penghuni. Hati-hati motor kalau menyeberang.",[opt("Terima kasih, Bu","close")])
		"ratna":
			var welcome:String="Mau makan apa? Nasi ayam masih hangat." if visits==0 else "Eh, "+str(profile["name"])+"! Mampir lagi, ya."
			if minute<420 or minute>=1230:dialog("Bu Ratna","Warung tutup dahulu. Besok buka pukul 07.00.",[opt("Baik, Bu","close")])
			else:dialog("Warteg Ratna",welcome+"\n\nNasi ayam Rp12.000 · +20 energi · 20 menit.\nBantu tiga pesanan untuk mencoba kerja part-time.",[opt("Beli nasi ayam · Rp12.000","meal",cash<12000),opt("Tanya pekerjaan · Rp35.000/shift","work_offer",not can_work()),opt("Pamit","close")])
		"alim":dialog("Warung Madura","Butuh air minum? Empat ribu. Warung buka sepanjang hari.",[opt("Beli air · Rp4.000","water",cash<4000),opt("Pamit","close")])
		"kiosk":dialog("Kios Jajan","Pisang goreng hangat. Lima ribu satu porsi.",[opt("Beli jajanan · Rp5.000","snack",cash<5000 or minute<480 or minute>=1200),opt("Pamit","close")])
		"nara":
			var speech:String="Hai, aku Nara. Kamu mahasiswa baru juga? Jalan ke kampus mana, ya?" if friend_count==0 else "Eh, "+str(profile["name"])+"! Orientasi sebentar lagi, nih."
			dialog("Nara",speech,[opt("Ngobrol · 10 menit","talk_nara"),opt("Sampai nanti","close")])

func handle_action(id:String)->void:
	if id.begins_with("roommate_"):
		var key:String=id.trim_prefix("roommate_")
		if npc_zones.get(key,"")==zone and zone==assigned():
			roommate_memory[key]=int(roommate_memory.get(key,0))+1
			advance_time(10)
			hud.show_toast(npcs[key].display_name+" mengingat percakapan kalian")
		close_dialog();return
	match id:
		"start":
			close_dialog();creator.open(profile);player.locked=true
		"close":close_dialog()
		"interact":
			if not pause_active():interact(nearest_target())
		"key":
			if stage==0:stage=1
			close_dialog();hud.show_toast("Kunci "+building_name()+" diterima")
		"unpack":
			if stage==1 and zone==assigned():
				stage=2;advance_time(20)
			close_dialog();hud.show_toast("Barang rapi. Buka agenda [M].")
		"agenda":
			if stage==2:stage=3;refresh()
			dialog("Agenda · Hari %d" % day,str(profile["name"])+"  |  Kos Bone — "+building_name()+"\nInstitut Buitenzorg\nOrientasi dimulai tujuh hari setelah kedatangan.\n\n"+quest_text(),[opt("Kembali","close")])
		"meal":
			if cash>=12000 and minute>=420 and minute<1230:
				cash-=12000;energy=mini(100,energy+20);visits+=1
				if stage==3:stage=4
				advance_time(20);hud.show_toast("-Rp12.000 · Energi +20")
			close_dialog()
		"water":
			if cash>=4000:
				cash-=4000;energy=mini(100,energy+8);advance_time(5);hud.show_toast("-Rp4.000 · Energi +8")
			close_dialog()
		"snack":
			if cash>=5000 and minute>=480 and minute<1200:
				cash-=5000;energy=mini(100,energy+10);advance_time(10);hud.show_toast("-Rp5.000 · Energi +10")
			close_dialog()
		"talk_nara":
			friend_count+=1;advance_time(10);close_dialog();hud.show_toast("Nara mengingat percakapan kalian")
		"study":
			study_count+=1;energy=maxi(0,energy-5);advance_time(25);close_dialog();hud.show_toast("Persiapan orientasi · "+str(study_count)+" kali belajar")
		"rest":
			energy=mini(100,energy+6);advance_time(15);close_dialog();hud.show_toast("Istirahat · Energi +6")
		"work_offer":
			if can_work():dialog("Shift pertama","Bu Ratna butuh bantuan untuk tiga pesanan.\nWaktu 75 menit · energi -20 · upah maksimal Rp35.000.",[opt("Mulai shift","work_start"),opt("Batal","close")])
			else:close_dialog()
		"work_start":
			if can_work():work_round=0;work_correct=0;next_order()
			else:close_dialog()
		"order0","order1","order2":
			if work_round<3:
				if int(id.right(1))==order_idx:work_correct+=1
				work_round+=1
				if work_round>=3:finish_work()
				else:next_order()
		"sleep":
			if stage>=4 and zone==assigned():
				day+=1;minute=420;energy=100;stage=5;clock_accum=0
				for n in npcs.values():n.update_schedule(minute,true)
				set_zone(assigned(),neighborhood.bed_at(assigned()))
				save_game()
				dialog("Hari %d · Pagi" % day,"Hari baru di Kos Bone. Lanjutkan kehidupan sehari-hari. Orientasi kampus masih akan dibangun pada tahap berikutnya.",[opt("Mulai hari","close")])
			else:close_dialog()
		"menu":dialog("Menu","Permainan dijeda. Simpan progres sebelum keluar.",[opt("Lanjut","close"),opt("Simpan progres","save"),opt("Muat simpanan","load",not FileAccess.file_exists(SAVE_PATH)),opt("Kontrol PC / HP","toggle_mobile"),opt("Mulai baru","confirm_reset")])
		"save":
			var done:bool=save_game()
			close_dialog();hud.show_toast("Progres tersimpan" if done else "Gagal menyimpan")
		"load":
			if load_game():close_dialog();hud.show_toast("Progres dimuat")
			else:dialog("Simpanan tidak tersedia","Mulai permainan baru atau simpan progres terlebih dahulu.",[opt("Kembali","close")])
		"toggle_mobile":hud.set_mobile(not hud.mobile_mode);close_dialog()
		"confirm_reset":dialog("Mulai permainan baru?","Buat karakter baru. Simpanan lama tidak ditimpa sampai kamu menyimpan lagi.",[opt("Buat karakter","start"),opt("Batal","close")])
		_:close_dialog()
	refresh()

func can_work()->bool:
	return stage>=4 and work_day!=day and minute>=420 and minute<1140 and energy>=20

func next_order()->void:
	order_idx=[1,2,0][work_round]
	dialog("Shift · Warteg Ratna","Pelanggan %d dari 3\n\n“Bu, saya pesan %s, ya.”" % [work_round+1,MENU_ITEMS[order_idx]],[opt(MENU_ITEMS[0],"order0"),opt(MENU_ITEMS[1],"order1"),opt(MENU_ITEMS[2],"order2")])

func finish_work()->void:
	var wage:int=20000+work_correct*5000
	cash+=wage;energy=maxi(0,energy-20);work_day=day;advance_time(75)
	dialog("Shift selesai","Pesanan benar %d/3 · Upah Rp%s · Energi -20." % [work_correct,hud.money_text(wage)],[opt("Terima upah","close")])
	hud.show_toast("+Rp"+hud.money_text(wage))

func new_game(update_profile:bool=true)->void:
	day=1;minute=480;cash=350000;energy=80;stage=0;visits=0;friend_count=0;work_day=0;study_count=0;clock_accum=0.0
	roommate_memory.clear()
	carrying=false
	player.set_carrying(false)
	neighborhood.show_placed_book(assigned(),false)
	if update_profile:profile=DEFAULT_PROFILE.duplicate(true)
	player.apply_profile(profile)
	for n in npcs.values():n.update_schedule(minute,true)
	set_zone("outside",neighborhood.spawn_at("outside"))
	refresh()

func save_game(path:String=SAVE_PATH)->bool:
	if testing and path==SAVE_PATH:path="user://p1_self_test.json"
	var file:=FileAccess.open(path,FileAccess.WRITE)
	if file==null:return false
	var p:=player.global_position
	var data:Dictionary={"version":2,"profile":profile,"zone":zone,"roommate_memory":roommate_memory,"carrying":carrying,"day":day,"minute":minute,"cash":cash,"energy":energy,"stage":stage,"visits":visits,"friend_count":friend_count,"study_count":study_count,"work_day":work_day,"position":[p.x,p.y,p.z],"camera_yaw":player.camera_yaw}
	file.store_string(JSON.stringify(data));file.close();return true

func load_game(path:String=SAVE_PATH)->bool:
	if not FileAccess.file_exists(path):return false
	var file:=FileAccess.open(path,FileAccess.READ)
	if file==null:return false
	var parsed:Variant=JSON.parse_string(file.get_as_text());file.close()
	if not parsed is Dictionary:return false
	var data:Dictionary=parsed
	if int(data.get("version",0))!=2:return false
	profile=normalize_profile(data.get("profile",{}))
	player.apply_profile(profile)
	day=maxi(1,int(data.get("day",1)));minute=clampi(int(data.get("minute",480)),0,1439);cash=maxi(0,int(data.get("cash",350000)));energy=clampi(int(data.get("energy",80)),0,100);stage=clampi(int(data.get("stage",0)),0,5)
	visits=maxi(0,int(data.get("visits",0)));friend_count=maxi(0,int(data.get("friend_count",0)));work_day=maxi(0,int(data.get("work_day",0)));study_count=maxi(0,int(data.get("study_count",0)))
	roommate_memory=data.get("roommate_memory",{})
	carrying=bool(data.get("carrying",false)) and stage==1
	player.set_carrying(carrying)
	neighborhood.show_placed_book(assigned(),stage>=2)
	var saved_zone:String=str(data.get("zone","outside"))
	if saved_zone!=assigned():saved_zone="outside"
	var pos:Array=data.get("position",[])
	var at:Vector3=neighborhood.spawn_at(saved_zone)
	if pos.size()==3:
		var candidate:=Vector3(float(pos[0]),maxf(float(pos[1]),.12),float(pos[2]))
		if (saved_zone=="outside" and absf(candidate.x)<20 and absf(candidate.z)<26) or (saved_zone==assigned() and absf(candidate.x-neighborhood.spawn_at(saved_zone).x)<5.4 and absf(candidate.z)<4.85):at=candidate
	set_zone(saved_zone,at)
	player.camera_yaw=float(data.get("camera_yaw",0));clock_accum=0
	for n in npcs.values():n.update_schedule(minute,true)
	refresh();return true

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
	await get_tree().physics_frame
	ok=expect(npcs.size()==8 and neighborhood.traffic.size()==8 and player.visual.pivots.size()>=10,"eight residents/vendors, eight animated traffic actors, 3D character pivots") and ok
	creator.open(DEFAULT_PROFILE);await get_tree().process_frame
	creator.gender_opt.select(0);creator.field.text="Bilal";creator.hair_opt.select(1);creator.shirt_opt.select(2);creator.update_preview()
	ok=expect(creator.is_open() and creator.actor.pivots.size()>=10 and creator.assignment.text.contains("Putra"),"live character creator male preview") and ok
	await get_tree().process_frame
	await get_tree().process_frame
	var c_rect:Rect2=creator.card.get_global_rect()
	var viewport_size:Vector2=get_viewport().get_visible_rect().size
	ok=expect(c_rect.position.x>=0 and c_rect.position.y>=0 and c_rect.end.x<=viewport_size.x+1 and c_rect.end.y<=viewport_size.y+1,"creator controls fit landscape viewport") and ok
	var audit:Dictionary=creator.actor.style_audit()
	ok=expect(audit["hair_count"]==1 and audit["selected"]=="HairWave" and int(audit["overrides"])>0,"actual hairstyle visibility and customizable material overrides") and ok
	var normals:int=0
	for item in neighborhood.materials.values():
		if item.normal_enabled:normals+=1
	ok=expect(normals>0 and neighborhood.walkers.size()==4,"textured surfaces use normals and public pedestrians are present") and ok
	creator._accept();close_dialog()
	ok=expect(profile["name"]=="Bilal" and profile["hair"]==1 and assigned()=="male" and zone=="outside","character acceptance stores custom appearance and gender") and ok
	var porch:bool=await walk_to(Vector3(-4.65,0,13.7))
	var owner_reached:bool=await walk_to(Vector3(-4.65,0,4.55))
	ok=expect(porch and owner_reached and nearest_target()=="chaca","walk through dense kos courtyard to Ibu Chaca") and ok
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
	ok=expect(carrying and is_instance_valid(player.carry_prop) and stage==1,"physical book pickup and carry") and ok
	var desk_reached:bool=await walk_to(Vector3(43.25,0,2.4))
	interact("desk_male")
	ok=expect(desk_reached and not carrying and neighborhood.books["male"].visible and stage==2 and minute==500,"walk to desk, place book and progress tutorial") and ok
	handle_action("agenda");close_dialog()
	interact("dika");hud.dialog_buttons.get_child(0).pressed.emit()
	ok=expect(int(roommate_memory.get("dika",0))==1,"same-building roommate conversation memory") and ok
	interact("exit_male")
	ok=expect(zone=="outside" and neighborhood.roots["outside"].visible,"exit to shared compound") and ok
	player.global_position=Vector3(3.1,.13,4.15)
	interact("ratna");hud.dialog_buttons.get_child(0).pressed.emit()
	ok=expect(stage==4 and cash==338000 and visits==1,"meal and economy retained") and ok
	handle_action("work_start");handle_action("order1");handle_action("order2");handle_action("order0")
	ok=expect(cash==373000 and work_correct==3 and work_day==1,"part-time wage survives refinement") and ok
	close_dialog()
	var tv:Node3D=neighborhood.traffic[0]["node"]
	var oldz:float=tv.position.z
	neighborhood.update_traffic(.6,minute,Vector3(8,0,0),true)
	ok=expect(not is_equal_approx(tv.position.z,oldz),"motorbike traffic advances down lane") and ok
	var temp:="user://p1_self_test.json"
	ok=expect(save_game(temp),"save P1 state") and ok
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
	DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
	print("SELF_TEST_RESULT: "+("PASS" if ok else "FAIL"))
	get_tree().quit(0 if ok else 1)
