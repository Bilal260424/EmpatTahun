extends RefCounted
## First semester: eight playable weeks after the orientation week.
## No mandatory grind: all activities remain available in free roam.
const FIRST_DAY:int=8
const WEEKS:int=8
const END_DAY:int=64
const THEMES:Array[String]=["Orientasi","Adaptasi","Tugas kelompok","Evaluasi tengah","Proyek","Kolaborasi","Persiapan akhir","Evaluasi akhir"]
const TRACKS:Array[String]=["study","work","social"]
const LABELS:Dictionary={"study":"Akademik","work":"Mandiri","social":"Relasi"}

## Each week offers three distinct contributions, one per track.
const PROJECTS:Array = [
 ["Peta ruang kuliah","Jaga meja registrasi","Kenalan kelompok"],
 ["Ringkasan materi","Bantu inventaris kelas","Diskusi teman kos"],
 ["Riset tugas kelompok","Siapkan perlengkapan","Koordinasi kelompok"],
 ["Latihan evaluasi","Rekap kebutuhan kelas","Belajar bersama Nara"],
 ["Rancang proposal","Siapkan bahan proyek","Bagi peran tim"],
 ["Analisis hasil proyek","Kelola perlengkapan","Rapat kolaborasi"],
 ["Persiapan presentasi","Siapkan ruang acara","Latihan bersama tim"],
 ["Evaluasi portofolio","Bantu penutupan acara","Refleksi bersama Nara"]
]

static func week(day:int)->int:
	if day<FIRST_DAY or day>=END_DAY:return -1
	return floori(float(day-FIRST_DAY)/7.0)

static func fresh()->Dictionary:
	return {"days":{},"reviews":{},"projects":{},"ending":""}

static func clean(raw:Variant)->Dictionary:
	var result:Dictionary=fresh()
	if not raw is Dictionary:return result
	var days:Variant=raw.get("days",{})
	if days is Dictionary:
		for key in days:
			var d:int=int(str(key))
			if d<FIRST_DAY or d>=END_DAY:continue
			var entries:Variant=days[key]
			if not entries is Dictionary:continue
			var valid:Dictionary={}
			for track:String in TRACKS:
				if bool(entries.get(track,false)):valid[track]=true
			result["days"][str(d)]=valid
	var reviews:Variant=raw.get("reviews",{})
	if reviews is Dictionary:
		for w in range(WEEKS):
			if bool(reviews.get(str(w),false)):result["reviews"][str(w)]=true
	var projects:Variant=raw.get("projects",{})
	if projects is Dictionary:
		for w in range(WEEKS):
			var track:String=str(projects.get(str(w),""))
			if track in TRACKS:result["projects"][str(w)]=track
	var ending:String=str(raw.get("ending",""))
	if ending in ["akademik","mandiri","relasi","seimbang"]:result["ending"]=ending
	return result

static func record(state:Dictionary,day:int,track:String)->bool:
	if week(day)<0 or track not in TRACKS:return false
	var key:String=str(day)
	var entries:Dictionary=state["days"].get(key,{}).duplicate()
	if entries.has(track):return false
	entries[track]=true
	state["days"][key]=entries
	return true

static func totals(state:Dictionary,from_day:int,to_day:int)->Dictionary:
	var counts:Dictionary={"study":0,"work":0,"social":0}
	for d in range(maxi(FIRST_DAY,from_day),mini(END_DAY-1,to_day)+1):
		var entries:Dictionary=state["days"].get(str(d),{})
		for track:String in TRACKS:
			if bool(entries.get(track,false)):counts[track]+=1
	return counts

static func review_week(state:Dictionary,w:int,day:int)->bool:
	if w<0 or w>=WEEKS or day<FIRST_DAY+(w+1)*7:return false
	if state["reviews"].has(str(w)):return false
	state["reviews"][str(w)]=true
	if w==WEEKS-1:state["ending"]=ending_for(totals(state,FIRST_DAY,END_DAY-1))
	return true

static func ending_for(counts:Dictionary)->String:
	var best:int=0
	var winner:String="seimbang"
	var tied:bool=false
	for track:String in TRACKS:
		var n:int=int(counts.get(track,0))
		if n>best:best=n;winner=track;tied=false
		elif n==best:tied=true
	if best==0 or tied:return "seimbang"
	return {"study":"akademik","work":"mandiri","social":"relasi"}.get(winner,"seimbang")

## Weekly projects are optional and can be completed only once per week.
static func project_done(state:Dictionary,w:int)->bool:
	return bool(state.get("projects",{}).get(str(w),false))

static func complete_project(state:Dictionary,day:int,track:String)->bool:
	var w:int=week(day)
	if w<0 or track not in TRACKS or project_done(state,w):return false
	state["projects"][str(w)]=track
	record(state,day,track)
	return true


static func project_title(w:int,track:String)->String:
	if w<0 or w>=WEEKS:return ""
	var i:int=TRACKS.find(track)
	if i<0:return ""
	return str(PROJECTS[w][i])
