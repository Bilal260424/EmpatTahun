extends RefCounted
class_name StudentLife

# Fictitious weekly spending envelopes. Housing and tuition are already paid
# in this prototype, no assumptions about family, intelligence, or worth.
const BUDGETS:Dictionary={
	"careful":{"name":"Anggaran ketat","start":180000,"weekly":180000,"description":"Ruang belanja lebih kecil; peluang kerja sampingan dan bantuan sama."},
	"balanced":{"name":"Anggaran seimbang","start":350000,"weekly":350000,"description":"Pilihan awal yang moderat."},
	"flexible":{"name":"Anggaran longgar","start":600000,"weekly":600000,"description":"Ruang belanja lebih besar, tetap perlu mengatur waktu dan tanggung jawab."}
}
const CLOTHES:Dictionary={
	"tee":{"name":"Kaos harian","price":0,"color":"#365f62"},
	"flannel":{"name":"Kemeja flanel","price":65000,"color":"#a45643"},
	"workshirt":{"name":"Workshirt","price":72000,"color":"#426b6d"},
	"tank":{"name":"Tank top","price":35000,"color":"#dbc6a4"},
	"hoodie":{"name":"Hoodie","price":88000,"color":"#596987"},
	"blazer":{"name":"Blazer kampus","price":105000,"color":"#4c5266"},
	"blouse":{"name":"Blouse","price":68000,"color":"#b87864"},
	"cardigan":{"name":"Cardigan","price":78000,"color":"#728a5a"},
}
const QUESTIONS:Array[Dictionary]=[
	{"question":"Kamu mendapat dua tugas dengan tenggat berbeda. Langkah yang paling baik untuk memulai?","options":["Catat tenggat dan pecah pekerjaan menjadi langkah kecil.","Tunggu hingga keduanya hampir jatuh tempo.","Kerjakan tanpa membaca instruksi."],"answer":0,"explain":"Membagi pekerjaan dan memprioritaskan tenggat membantu mengatur beban."},
	{"question":"Kamu menggunakan gagasan dari tulisan orang lain. Apa yang perlu dilakukan?","options":["Ganti beberapa kata saja.","Catat dan cantumkan sumbernya.","Hapus nama penulis dari catatan."],"answer":1,"explain":"Sumber yang jelas adalah bagian dari integritas akademik."},
	{"question":"Setelah kelas, kamu belum memahami materi. Tindakan yang tepat?","options":["Anggap semua orang sudah paham.","Langsung berhenti belajar.","Tulis pertanyaan lalu diskusikan dengan dosen atau teman."],"answer":2,"explain":"Bertanya dan berdiskusi adalah bagian dari proses belajar."},
]
static func relation_level(score:int)->String:
	if score>=70:return "Dekat"
	if score>=35:return "Akrab"
	if score>=15:return "Kenal"
	if score>0:return "Baru kenal"
	return "Belum bertemu"
