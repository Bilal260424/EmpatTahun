extends RefCounted
class_name CastDesign

# Fictional adult characters; Chaca is inspired by the user's description,
# not a reconstruction of any real person's appearance.
const PEOPLE:Dictionary={
	"chaca":{"outfit":"blouse","shirt":"#c89446","pants":"#42332c","hair":3,"hair_color":"#422c25","skin":"#c89574","accessories":["earrings","satchel","watch"],"shape":[1.00,1.00,1.00],"variant":1,"kind":"tetangga","bio":"Pengusaha kos muda. Modis, tanggap, dan suka menyapa penghuni."},
	"ratna":{"outfit":"apron","shirt":"#a74d35","pants":"#453b32","hair":4,"hair_color":"#8a5b42","skin":"#ae784b","accessories":[],"shape":[1.12,.91,1.12],"variant":2,"kind":"tetangga","bio":"Pemilik warteg yang hafal pesanan pelanggan tetap."},
	"alim":{"outfit":"workshirt","shirt":"#b39b64","pants":"#393936","hair":5,"hair_color":"#384c53","skin":"#aa714a","accessories":["beard","watch"],"shape":[1.08,.97,1.05],"variant":3,"kind":"tetangga","bio":"Penjaga warung yang selalu punya cerita soal lingkungan ini."},
	"nara":{"outfit":"cardigan","shirt":"#6c7d96","pants":"#42415a","hair":2,"hair_color":"#3d2c2b","skin":"#e1ab7e","accessories":["satchel"],"shape":[.96,1.02,.96],"variant":4,"kind":"teman","bio":"Mahasiswa baru, penggemar fotografi dan jalan sore."},
	"dika":{"outfit":"workshirt","shirt":"#44656a","pants":"#6d5c43","hair":0,"hair_color":"#292525","skin":"#bd8053","accessories":["watch"],"shape":[1.02,1.04,1.0],"variant":5,"kind":"teman","bio":"Teman kos yang suka futsal dan rajin mencari informasi beasiswa."},
	"reza":{"outfit":"flannel","shirt":"#a3543c","pants":"#3e4650","hair":1,"hair_color":"#3c2922","skin":"#ddaa86","accessories":["glasses"],"shape":[.91,1.06,.94],"variant":6,"kind":"teman","bio":"Pendiam, suka desain dan selalu lupa waktu saat berkarya."},
	"nisa":{"outfit":"cardigan","shirt":"#6e8858","pants":"#665742","hair":4,"hair_color":"#b08b73","skin":"#bd8c69","accessories":["glasses","satchel"],"shape":[.95,1.01,.98],"variant":7,"kind":"teman","bio":"Suka menanam tanaman kecil dan aktif mencari teman belajar."},
	"sela":{"outfit":"hoodie","shirt":"#985c74","pants":"#484b5a","hair":3,"hair_color":"#272b2d","skin":"#b78562","accessories":["earrings"],"shape":[1.04,.95,1.05],"variant":8,"kind":"teman","bio":"Ceria, tertarik organisasi dan kegiatan seni."},
	"bimo":{"outfit":"workshirt","shirt":"#506b91","pants":"#343b40","hair":1,"hair_color":"#2e2925","skin":"#c18b5e","accessories":["watch"],"shape":[1.04,1.0,1.03],"variant":9,"kind":"tetangga","bio":"Suka membetulkan kipas dan barang elektronik mahasiswa."},
	"ayu":{"outfit":"blouse","shirt":"#864c62","pants":"#927448","hair":2,"hair_color":"#493127","skin":"#d8a57d","accessories":["earrings","watch"],"shape":[.98,1.04,.97],"variant":10,"kind":"tetangga","bio":"Pemilik toko pakaian Sela Sandang, teliti memilih bahan."},
	"andi":{"outfit":"apron","shirt":"#b87742","pants":"#51463c","hair":4,"hair_color":"#40302a","skin":"#b87d55","accessories":[],"shape":[1.04,.97,1.04],"variant":11,"kind":"tetangga","bio":"Ibu Sopi menjual gorengan hangat di sebelah Warung Abah Toto."},
	"uni":{"outfit":"apron","shirt":"#436c62","pants":"#403a32","hair":4,"hair_color":"#a1715f","skin":"#b78467","accessories":[],"shape":[1.06,.94,1.07],"variant":12,"kind":"tetangga","bio":"Peracik kopi sederhana dengan ingatan kuat tentang pelanggan."},
	"tono":{"outfit":"tank","shirt":"#8c6946","pants":"#4d4b38","hair":0,"hair_color":"#3f3226","skin":"#946445","accessories":["beard"],"shape":[1.14,1.0,1.14],"variant":13,"kind":"tetangga","bio":"Pedagang buah yang datang sejak pagi."},
	"maya":{"outfit":"blazer","shirt":"#565771","pants":"#353343","hair":3,"hair_color":"#392b27","skin":"#d5a77e","accessories":["glasses","watch","earrings"],"shape":[1.0,1.06,.98],"variant":14,"kind":"mentor","bio":"Dr. Maya, dosen yang mengutamakan rasa ingin tahu dan integritas."},
	"arga":{"outfit":"workshirt","shirt":"#c1a480","pants":"#38434a","hair":0,"hair_color":"#3c3431","skin":"#b18460","accessories":["glasses","beard","watch"],"shape":[1.08,1.07,1.07],"variant":15,"kind":"mentor","bio":"Pak Arga, pembimbing akademik yang gemar memberi contoh praktis."},
	"fikri":{"outfit":"hoodie","shirt":"#b16e33","pants":"#334847","hair":1,"hair_color":"#282928","skin":"#c89369","accessories":["backpack"],"shape":[.94,1.05,.96],"variant":16,"kind":"teman","bio":"Kakak tingkat yang mengenalkan kehidupan organisasi kampus."},
	"rina":{"outfit":"workshirt","shirt":"#bd3d34","pants":"#323d45","hair":3,"hair_color":"#3e2e2a","skin":"#c28f69","accessories":["watch"],"shape":[.97,1.02,.97],"variant":17,"kind":"tetangga","bio":"Kasir Indoapril, ramah dan cepat membantu pelanggan."},
	"galih":{"outfit":"workshirt","shirt":"#327752","pants":"#383e36","hair":0,"hair_color":"#32312b","skin":"#a67847","accessories":["watch"],"shape":[1.04,1.01,1.02],"variant":18,"kind":"tetangga","bio":"Kasir Alfamada yang punya hobi merawat motor."},
	"eko":{"outfit":"apron","shirt":"#956032","pants":"#39464a","hair":5,"hair_color":"#4f625d","skin":"#b07b58","accessories":["beard"],"shape":[1.10,.99,1.10],"variant":19,"kind":"tetangga","bio":"Pedagang bakso yang ramah kepada anak kos."},
}

const CONVERSATIONS:Dictionary={
	"andi":["Gorengannya baru matang, Nak. Mau pisang atau nanti dulu?","Kalau sore biasanya anak kos mampir sebelum pulang."],
	"chaca":["Kalau ada yang rusak di kamar, kabari aku, ya. Aku ingin penghuni merasa nyaman.","Aku lagi menyiapkan renovasi kecil. Kalau ada saran, bilang aja."],
	"ratna":["Mahasiswa baru biasanya suka bingung milih lauk. Makan yang cukup, ya.","Jam makan siang selalu ramai. Kalau mau bantu, aku butuh tangan tambahan."],
	"alim":["Kalau malam butuh sesuatu, mampir. Warung tetap buka.","Anak kos biasanya datang pas air galonnya habis."],
	"nara":["Aku ingin memotret suasana kampus habis hujan. Kamu suka jalan-jalan?","Kalau ada waktu, kita cari tempat ngobrol yang tenang."],
	"dika":["Aku mau cari tim futsal. Tapi jadwal kuliah dulu yang perlu diberesin.","Kalau ada info beasiswa, nanti aku kirim. Kita saling bantu."],
	"reza":["Aku suka gambar. Mungkin suatu saat bikin poster acara kampus.","Aku sedang nyoba menyusun jadwal biar nggak begadang terus."],
	"nisa":["Kamar kecil masih bisa jadi tempat nyaman, lho. Aku mulai dari tanaman kecil.","Kalau tugas nanti berat, kita bisa belajar bareng."],
	"sela":["Aku pengin coba kepanitiaan seni. Kamu tertarik organisasi?","Jangan lupa istirahat di sela-sela kegiatan, ya."],
	"bimo":["Ada kipas rusak? Aku suka membongkar barang elektronik.","Beli barang yang memang kamu butuhin dulu. Hemat ruang juga."],
	"ayu":["Pilih pakaian sesuai gaya kamu. Nggak harus mahal untuk terlihat rapi.","Flanel bagus buat sore yang dingin di Buitenzorg."],
	"maya":["Kuliah bukan sekadar nilai. Biasakan bertanya, mendengar, dan menulis sumber.","Persiapan kecil setiap hari membuat belajar lebih ringan."],
	"arga":["Coba atur target belajar yang realistis. Jangan tunggu ujian baru mulai.","Kalau tidak paham, tanyakan. Berpura-pura paham justru menyulitkan."],
	"fikri":["Organisasi itu tempat belajar, bukan satu-satunya ukuran sukses.","Kalau tertarik kepanitiaan, lihat jadwal dan waktu luang dulu."],
}
static func get_design(id:String)->Dictionary:
	return PEOPLE.get(id,{})

# Follow-ups unlock through existing relationship progress.
const FOLLOW_UPS:Dictionary={
	"chaca":"Gimana kamar barunya? Kalau ada yang kurang, bilang aku aja. Kita cari solusinya.",
	"ratna":"Kalau nanti warung lagi ramai, Ibu senang kalau kamu mampir bantu.",
	"nara":"Kemarin aku lihat cahaya bagus di kampus. Jadi pengin motret bareng teman-teman.",
	"dika":"Aku masih nyari teman futsal. Tapi jangan sampai jadwal kuliah berantakan, ya.",
	"reza":"Aku lagi bikin desain buat acara kampus. Kadang enak juga ada teman buat tukar pikiran.",
	"nisa":"Tanaman di kamar mulai tumbuh. Ternyata dirawat sedikit tiap hari ada hasilnya.",
	"sela":"Aku lagi cari teman buat kegiatan seni. Kalau kamu tertarik, kabarin aku.",
	"maya":"Bagus kamu tetap latihan. Yang penting bukan sekadar skor, tapi memahami alasannya.",
	"arga":"Coba susun jadwal yang realistis. Sisakan waktu buat istirahat juga.",
	"fikri":"Kalau sudah kenal lingkungan sini, nanti coba ikut kegiatan kampus. Pelan-pelan aja.",
	"andi":"Sekarang sudah jadi langganan, nih. Gorengan hangat biasanya ada lagi sore.",
	"alim":"Kalau butuh keperluan kos, cek dulu di warung. Anak kos sering lupa beli sabun."
}
