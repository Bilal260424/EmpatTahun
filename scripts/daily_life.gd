extends RefCounted
## Optional daily activities. Progress is earned by playing, never by opening menus.
const GOALS: Array[Dictionary] = [
	{"id":"social","title":"Sapa kenalan","hint":"Ngobrol dengan salah satu warga atau teman kos."},
	{"id":"study","title":"Waktu belajar","hint":"Baca panduan di meja kamar atau ikuti latihan PKU."},
	{"id":"food","title":"Isi tenaga","hint":"Beli makanan di warung atau kedai."},
	{"id":"work","title":"Bantu warung","hint":"Selesaikan satu shift di Warteg Ratna."}
]
static func daily(day:int)->Array[Dictionary]:
	# Two rotating opportunities; the player is never required to complete them.
	var out:Array[Dictionary]=[]
	var first:int=posmod(day-1,GOALS.size())
	out.append(GOALS[first])
	out.append(GOALS[posmod(first+1,GOALS.size())])
	return out

static func contains(day:int, event:String)->bool:
	for goal:Dictionary in daily(day):
		if goal["id"]==event:return true
	return false
