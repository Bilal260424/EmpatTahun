# Game Design Document
## Proyek simulator kehidupan mahasiswa Indonesia

**Versi:** 0.3 · 25 Desember 2026  
**Status:** Prototype P1 / dokumen kerja  
**Judul:** Belum ditetapkan (nama kerja: Empat Tahun)
**Kampus fiktif:** Institut Buitenzorg (nama yang diusulkan pemilik proyek)  
**Tujuan dokumen:** Menyimpan keputusan desain, menetapkan lingkup prototipe, dan mendokumentasikan usulan yang akan dibahas bersama.  
**Catatan:** Tidak ada afiliasi dengan institusi pendidikan nyata. Semua nama kampus, lokasi spesifik, karakter, merek, dan identitas visual akan dirancang secara fiktif.

### Status keputusan
- **DISEPAKATI**: keputusan eksplisit pemilik proyek.
- **SEMENTARA**: arah kerja yang diterima sementara; bisa disempurnakan setelah diskusi/playtest.
- **USULAN**: rancangan awal untuk diuji/didiskusikan; belum menjadi keputusan final.
- **TERBUKA**: menunggu keputusan sebelum pengembangan fitur terkait.

## 1. Visi dan identitas

**DISEPAKATI:** Game simulasi kehidupan mahasiswa Indonesia dengan perspektif third person, dunia semi-open world, nuansa realistis, emosional, dan humor. Waktu berjalan secara harian dengan time skip. Tujuan utama ialah lulus; perjalanan dan ending berbeda menurut keputusan pemain dalam misi utama dan sampingan. Game menargetkan PC serta HP. Pemain dapat bekerja part-time untuk memperoleh uang.

**Janji pengalaman (USULAN):** Pemain merasakan kehidupan mahasiswa yang bebas, penuh pilihan, dan berkembang secara personal. Tidak ada satu jalan hidup yang dianggap mutlak paling baik.

**Pilar desain (USULAN):**
1. Kehidupan mahasiswa yang autentik: pengalaman kampus, kos, pertemanan, tantangan akademik, dan uang.
2. Kebebasan dengan konsekuensi: keputusan membuka dan menutup kesempatan tanpa menghukum pemain secara sewenang-wenang.
3. Perkembangan karakter: kemampuan, pengalaman, relasi, dan pilihan hidup terbentuk melalui kegiatan.
4. Aksesibilitas lintas platform: interaksi, UI, dan performa harus nyaman di PC dan HP.
5. Dunia terasa hidup: orang yang memiliki rutinitas, tempat langganan yang mengenali pemain, dan komunitas yang berubah seiring perjalanan kuliah.

**Referensi pengalaman (DISEPAKATI):** ritme keseharian, rasa komunitas, dan hubungan karakter sebagai inspirasi genre dari Stardew Valley. Tidak menyalin karakter, cerita, peta, antarmuka, visual, musik, dialog, atau aset permainan tersebut; simulator kampus ini mempunyai sistem, dunia, dan identitas orisinal.

## 2. Struktur perjalanan

| Bab | Peran naratif | Contoh misi utama |
|---|---|---|
| Prolog | Kedatangan mahasiswa rantau | Tiba di kos, mengenali fasilitas, mempersiapkan orientasi |
| Minggu orientasi | Awal pertemanan dan adaptasi | Mengikuti orientasi mahasiswa baru |
| Tahun pertama | Pendidikan umum dan eksplorasi | Mengikuti kuliah, menyelesaikan tugas dan ujian |
| Tahun kedua | Masuk program studi dan pendalaman | Menyelesaikan kegiatan akademik lanjutan |
| Tahun ketiga | Pengembangan kapasitas dan arah karier | Memenuhi persyaratan akademik; persiapan tugas akhir |
| Tahun keempat | Penyelesaian studi | Tugas akhir, sidang, dan kelulusan |
| Epilog | Rekap perjalanan | Wisuda dan konsekuensi kehidupan setelah lulus |

Struktur mengikuti visi pemilik proyek. Detail akademik, syarat akademik, jenis jurusan, durasi setiap bab, dan aturan pengulangan/remediasi masih **TERBUKA**. Tidak mengikuti sistem institusi nyata secara literal.

## 3. Core gameplay loop (USULAN)

1. Pemain memeriksa agenda dan kondisi karakter.
2. Pemain memilih tujuan serta memutuskan bagaimana menggunakan waktu dan uang.
3. Pemain menjelajahi kawasan dan berinteraksi dengan lingkungan/NPC.
4. Pemain memainkan aktivitas akademik, sosial, pekerjaan, atau kegiatan sehari-hari.
5. Hasil aktivitas mengubah uang, energi, relasi, keterampilan, dan progres misi.
6. Pemain menutup hari dan melanjutkan agenda berikutnya; peristiwa besar mengarahkan perkembangan cerita.
   
**Prinsip:** beberapa aktivitas bersaing atas waktu yang sama, tetapi pemain diberi informasi yang cukup sebelum memilih. Misi utama memberi arah; misi sampingan menambah peluang dan jalur cerita.

## 4. Prolog — pengalaman hari pertama (USULAN)

| Urutan | Pengalaman pemain | Tujuan desain |
|---|---|---|
| 1 | Karakter tiba di depan kos bersama barang bawaan | Memperkenalkan dunia dan suasana merantau |
| 2 | Berinteraksi dengan pengelola kos dan menerima akses kamar | Tutorial interaksi dan pengenalan NPC |
| 3 | Menata beberapa barang sederhana di kamar | Belajar kamera, pergerakan, interaksi dan inventaris |
| 4 | Menerima informasi orientasi melalui ponsel dalam game | Memperkenalkan agenda dan misi utama |
| 5 | Menjelajahi lingkungan sekitar: warung, toko, titik transportasi | Memperkenalkan navigasi dan pengeluaran |
| 6 | Menentukan aktivitas malam: berkenalan, mencari pekerjaan, atau beristirahat | Memperkenalkan kebebasan, waktu, dan konsekuensi |
| 7 | Tidur dan menyimpan progres | Transisi ke hari berikutnya |

**Hasil yang diharapkan:** pemain telah mengerti kontrol, interaksi, agenda, saldo dan sistem waktu tanpa tutorial panjang. Detail dialog, NPC, tata letak kos, saldo awal, dan pilihan latar belakang belum dikunci.

## 5. Dunia dan eksplorasi

**DISEPAKATI:** semi-open world dengan institusi fiktif. Nama kampus usulan pemilik proyek: Institut Buitenzorg. Nama kota, kawasan dan identitas visual masih terbuka.

| Kawasan | Isi | Rencana |
|---|---|---|
| Lingkungan kos | Kamar, area bersama, gang, NPC tetangga | Prototipe |
| Kawasan sekitar kos | Warteg langganan, warung Madura, toko ritel fiktif Indoapril/Alfamada, kios UMKM, jalan, tempat kerja awal | Vertical slice / ekspansi |
| Kampus | Area orientasi, kelas, perpustakaan, ruang organisasi | Vertical slice / ekspansi |
| Pusat kota | Pertokoan, tempat kerja, kegiatan sosial | Produksi selanjutnya |
| Kawasan tambahan | Lokasi magang, penelitian, rekreasi | Setelah core loop terbukti |

Peta dibuat orisinal; atmosfer tropis kawasan mahasiswa Bogor dapat menjadi referensi umum, tanpa menyalin nama, denah, logo, maupun aset institusi nyata.

### 5.1 Pusat kehidupan sekitar kos

| Lokasi | Aktivitas | Fungsi sosial dan ekonomi |
|---|---|---|
| Warteg langganan | Makan, memilih menu, berbincang | Harga, preferensi pelanggan, NPC pemilik; kesempatan shift |
| Warung Madura | Membeli kebutuhan harian dan camilan | Jam operasional khas; kabar lingkungan; stok berubah |
| Indoapril | Belanja, cari lowongan part-time | Toko ritel fiktif; kasir, restok, promosi dalam game |
| Alfamada | Belanja, cari lowongan part-time | Toko ritel fiktif dengan identitas orisinal; alternatif belanja |
| Kios UMKM | Jajan, membeli produk lokal | Pelaku usaha, variasi dagangan dan cerita sampingan |
| Gang kos dan area komunal | Bertemu tetangga dan mahasiswa | Aktivitas terjadwal, percakapan, peristiwa lingkungan |

Nama Indoapril dan Alfamada dipertahankan sebagai nama kerja usulan pemilik proyek. Identitas grafis, warna, logo, desain bangunan dan signage harus dirancang berbeda dari merek riil; untuk rilis publik nama serta desain perlu ditinjau agar tidak menimbulkan kesan afiliasi atau kebingungan. Institut Buitenzorg juga merupakan nama kerja yang perlu diperiksa ketersediaannya sebelum rilis.

**USULAN pengalaman:** lokasi tidak sekadar objek dekorasi. Toko memiliki layanan, jam buka, pegawai, barang yang relevan, serta kondisi buka/tutup. NPC sekitar kos memiliki rutinitas dan alasan berada di lokasi tertentu. Mulai dengan satu gang yang padat dan berfungsi, baru perluas jumlah lokasi.

## 6. Sistem utama

### 6.1 Waktu dan kalender
**DISEPAKATI:** simulasi hari dengan time skip.  
**USULAN:** gunakan jam game, agenda peristiwa, dan pergantian hari melalui istirahat. Periode tanpa pilihan bermakna dapat dikompresi melalui transisi bab. Waktu berhenti pada menu jeda dan pengaturan. Laju jam, durasi hari aktif, dan konsekuensi keterlambatan ditentukan setelah playtest.

### 6.2 Karakter dan progres
Pendekatan karakter hibrida (nama dan penampilan dapat dikustomisasi, premis mahasiswa baru yang merantau) dan pilihan latar ekonomi dicatat sebagai **SEMENTARA** berdasarkan persetujuan umum atas rancangan sebelumnya; detail pilihan masih perlu konfirmasi. Untuk P0, satu kondisi awal standar cukup.

Atribut awal yang **DIUSULKAN**: progres akademik, energi, kesejahteraan, relasi sosial, kepemimpinan, keterampilan profesional, dan saldo uang. Atribut bukan penilaian moral. Kondisi sulit dapat dipulihkan melalui pilihan yang masuk akal. Pemain melihat dampak perubahan dan penyebabnya.

### 6.3 Ekonomi dan pekerjaan part-time
**DISEPAKATI:** pemain bisa memperoleh uang melalui part-time.

**USULAN:** pendapatan dapat berasal dari uang bulanan, pekerjaan part-time, freelance, atau bantuan sesuai latar cerita. Pengeluaran mencakup kos, makan, transportasi, kebutuhan kuliah, dan aktivitas sosial. Pekerjaan menggunakan waktu serta energi dan dapat meningkatkan keterampilan atau relasi.

| Pekerjaan kandidat | Interaksi utama | Potensi hasil nonfinansial |
|---|---|---|
| Pelayan warung | Catat pesanan, antar pesanan | Komunikasi |
| Barista | Siapkan menu sesuai pesanan | Ketelitian |
| Kasir/toko | Kelola transaksi dan restok | Manajemen |
| Crew event | Tangani tugas acara | Kerja sama dan koneksi |
| Tutor atau freelance | Selesaikan tugas/mini-game | Kompetensi bidang terkait |

Untuk vertical slice, fokus pada **satu** pekerjaan yang dapat dimainkan dan dibuktikan menyenangkan. Besaran upah, biaya hidup, dan jadwal shift masih variabel balancing, bukan angka final.

### 6.4 Misi
- Misi utama: persyaratan kemajuan cerita dan kelulusan.
- Misi sampingan: organisasi, pertemanan, relasi romantis opsional, kerja, olahraga, kompetisi dan eksplorasi.
- Setiap misi memiliki syarat muncul, tujuan, rentang waktu (jika relevan), hasil, dan dampak.
- Kegagalan sesekali tidak otomatis mengakhiri permainan; jalur remediasi akan dirancang. Mekanisme penundaan kelulusan belum ditetapkan.

### 6.5 Relasi dan NPC — Living Community

**DISEPAKATI:** NPC harus terasa hidup; beberapa NPC dapat menjadi pasangan romantis. Romansa bukan misi wajib untuk lulus.

**USULAN sistem NPC berlapis:**
- **NPC inti:** mahasiswa, tetangga, pemilik warteg/warung, penjaga toko, rekan organisasi dan calon pasangan. Memiliki identitas, jadwal, preferensi, hubungan, kondisi, dan beberapa peristiwa personal.
- **NPC pendukung:** pekerja dan warga dengan peran, jadwal dan dialog situasional yang lebih ringan.
- **NPC latar:** pejalan kaki dan pengunjung untuk suasana. Tidak harus memiliki profil relasi atau quest lengkap.

**Model rutinitas:** data jadwal harian dengan lokasi dan aktivitas, disesuaikan hari, cuaca, peristiwa dan status hubungan. NPC berpindah lokasi sesuai kebutuhan; saat area tidak dimuat, status dapat disimulasikan secara ringkas dan lokasi diperbarui ketika pemain mendekat. Tidak mengandalkan akses AI generatif daring. Fitur proaktif seperti dialog dan ajakan dipicu oleh kondisi yang ditentukan secara lokal.

Contoh nonfinal:
| NPC | Pagi | Siang | Sore/malam | Interaksi yang berkembang |
|---|---|---|---|---|
| Pemilik warteg | Persiapan masakan | Melayani makan siang | Beres-beres atau tutup | Mengingat menu favorit; meminta bantuan saat ramai |
| Penjaga warung | Shift pagi atau menerima stok | Layani pembeli | Shift berganti | Mengenali pelanggan, memberi informasi lokal |
| Teman kos | Kuliah | Makan/kelas | Belajar atau kumpul | Menyapa spontan, mengajak kegiatan, meminta bantuan |
| Mahasiswa pekerja part-time | Kuliah | Belajar dan bertemu teman | Bekerja | Jadwal kuliah dan kerja memengaruhi kesempatan bertemu |

**Memori dan hubungan (USULAN):** simpan peristiwa penting (percakapan, pertolongan, komitmen, konflik, kegiatan bersama) sebagai flag atau riwayat terbatas. Dialog dapat merujuk keputusan relevan tanpa perlu menyimpan seluruh percakapan. Kedekatan, kepercayaan, dan konflik dapat berubah; konsekuensi tidak dihitung hanya dari frekuensi memberi hadiah. NPC tetap memiliki kehidupan saat pemain tidak berinteraksi.

**Pekerjaan dan relasi terhubung:** pelanggan langganan dapat membuka percakapan, kenalan baru, informasi lowongan, atau misi. Kesempatan kerja mengikuti kebutuhan usaha dan jadwal, tidak dijamin oleh kedekatan.

### 6.6 Relasi romantis (USULAN)
- Beberapa NPC mahasiswa dewasa tersedia sebagai jalur romantis; semua tokoh bisa pula menjadi teman, sesuai interaksi dan preferensi kedua pihak. Tidak semua NPC merupakan kandidat pasangan.
- Tahap hubungan kandidat: kenalan, teman, dekat, pengungkapan ketertarikan, berpacaran (jika kedua pihak setuju), hubungan berkembang, atau berpisah.
- Kualitas relasi ditentukan oleh waktu bersama, komunikasi, rasa percaya, kompatibilitas, serta pilihan dalam peristiwa penting; hadiah hanya salah satu bentuk interaksi.
- NPC memiliki agenda, tujuan akademik, dan batasan pribadi. Pemain tidak bisa memaksa hubungan; penolakan dihormati.
- Hubungan bersifat opsional dan tidak menghambat kelulusan. Romansa juga dapat memunculkan epilog hubungan: tetap bersama, berpisah baik-baik, hubungan jarak jauh, atau fokus pada jalur masing-masing.
- Jumlah kandidat, identitas, preferensi romansa, cerita personal, dan kedalaman dialog belum ditentukan. Usulan slice: maksimal dua karakter kandidat sebagai uji sistem, tanpa mengunci siapa mereka.

### 6.7 Akademik dan kehidupan sosial (USULAN)
Aktivitas kuliah/ujian, kerja, dan hubungan menggunakan kalender bersama. Peristiwa akademik tetap menjadi tulang punggung kelulusan; interaksi sosial tidak menggantikannya. NPC dapat mengajak kegiatan, menyampaikan kabar atau memberi konsekuensi atas janji yang terlewat.

### 6.8 Multiple ending
**DISEPAKATI:** ending berubah mengikuti misi utama dan sampingan.

**USULAN:** kelulusan menjadi tujuan naratif, sedangkan epilog menggambarkan pencapaian akademik, karier, organisasi, ekonomi, relasi, dan refleksi karakter. Ending berupa kombinasi pencapaian, bukan satu skor atau peringkat moral. Contoh jalur: akademisi, pemimpin, pengusaha, profesional, seimbang, atau bertahan melewati kesulitan. Nama, persyaratan, dan aturan kombinasi ending masih terbuka.

## 7. Presentasi, kontrol dan teknis

| Aspek | Rancangan awal (USULAN, kecuali ditandai) |
|---|---|
| Perspektif | Third person **DISEPAKATI** |
| Dunia | Semi-open world **DISEPAKATI** |
| Tone | Realistis, emosional, humor **DISEPAKATI** |
| Platform | PC dan HP **DISEPAKATI** |
| Engine | Godot 4 sebagai kandidat; uji ekspor dan performa sebelum dikunci |
| Arah aset | 3D stylized low-poly orisinal, Blender sebagai kandidat |
| PC | Keyboard/mouse dengan pengaturan sensitivitas |
| HP | Virtual joystick, kamera sentuh, tombol konteks |
| UI | HUD ringkas; agenda dan ponsel dalam game; teks terbaca di layar kecil |
| Save | Lokal, dengan autosave saat transisi hari dan manual save bila dibutuhkan |
| Orientasi HP | Landscape sebagai kandidat |
| Target build awal | PC dan Android; iOS dinilai setelah kebutuhan perangkat dan biaya distribusi jelas |

Kendali PC dan HP berbagi peta aksi yang sama agar gameplay tidak berbeda secara substantif. Ukuran dunia dan kualitas aset perlu diuji pada perangkat nyata; target FPS, spesifikasi minimum, dan ukuran unduhan belum ditetapkan.

## 8. Lingkup pengembangan

### Prototype P0 — satu hari di kos
**Tujuan:** membuktikan bahwa pergerakan, kamera, interaksi, HUD sederhana, waktu, dan transisi antarhari berfungsi.
- Kendali third person.
- Greybox kamar kos dan lingkungan kecil.
- Satu NPC dengan jadwal sederhana dan beberapa objek interaktif.
- Satu misi tutorial, satu pilihan aktivitas bebas.
- Jam, saldo, dan energi dasar.
- Tes skema kontrol keyboard/mouse dan touch.
- Save/load lokal dasar sebagai target teknis.

Tidak termasuk map penuh, sistem akademik lengkap, narasi empat tahun, karakter final, atau semua pekerjaan.

### Vertical slice V1 — minggu pertama
**Tujuan:** membuktikan kualitas satu rangkaian hidup mahasiswa yang representatif.
- Kos, kawasan sekitar, bagian kampus untuk orientasi.
- Kalender ringkas, main quest dan side quest.
- NPC berulang dengan jadwal, memori situasional dan relasi sederhana; minimal satu pekerjaan part-time yang dapat dimainkan dan dibayar.
- Target usulan: satu warteg berfungsi, satu warung/toko berfungsi, sejumlah kios latar, dan dua NPC mahasiswa sebagai calon jalur hubungan untuk menguji sistem; tempat lain ditambahkan setelah loop teruji.
- Konsekuensi pilihan terhadap jadwal, kondisi karakter, dan relasi.
- Build PC dan uji Android.
  
Jumlah hari, NPC dan aset final akan ditentukan sesudah P0.

### Produksi selanjutnya
- Alpha: tahun pertama, sistem akademik dan organisasi.
- Beta: semua periode studi dan variasi ending.
- Release: uji performa, bug, aksesibilitas, platform dan distribusi.

## 9. Kriteria keberhasilan P0 (USULAN)
- Pemain dapat bergerak dan melihat lingkungan menggunakan kontrol PC maupun touch.
- Pemain dapat menuntaskan prolog sederhana tanpa instruksi eksternal.
- Waktu berjalan, pilihan aktivitas memiliki konsekuensi teramati, hari dapat berakhir.
- Data inti progres (termasuk status dan memori NPC yang relevan) bertahan setelah save/load.
- Prototipe dapat dimainkan tanpa error yang menghambat penyelesaian.
- Pengembangan fase berikutnya hanya ditambah setelah loop dasar teruji.

## 10. Agenda keputusan selanjutnya
1. Konfirmasi detail karakter hibrida dan pilihan latar ekonomi yang diterima sementara.
2. Definisikan durasi hari dan time skip, termasuk jadwal NPC selama hari aktif.
3. Tentukan prototipe kawasan kos: tata letak gang, kos, warteg, warung, kios dan jalur menuju kampus.
4. Nama kota/kos, identitas visual kampus dan merek toko fiktif; audit kemiripan sebelum rilis.
5. Gaya visual, engine dan perangkat minimum: uji referensi serta hardware.
6. Lingkup karier/kelulusan, narasi, karakter kandidat romansa dan mekanik akademik.

### Riwayat versi
- v0.1: mencatat empat keputusan awal pemilik proyek, visi kelulusan, misi sampingan dan sistem part-time; mengusulkan struktur perjalanan, prolog, core loop, teknis, dan batas lingkup prototipe.

- v0.2: nama kampus Institut Buitenzorg (nama kerja), lingkungan usaha sekitar kos, NPC hidup berjadwal dan berlapis, relasi romantis dengan beberapa kandidat, serta referensi pengalaman komunitas. Menjaga v0.1 sebagai arsip keputusan.

## 11. Update keputusan v0.3 — Kos Bone, karakter, dan kawasan padat

**DISEPAKATI oleh pemilik proyek:**
- Produksi fokus pada satu kawasan kos terlebih dahulu, dengan masterplan kampus dan kawasan lain dirancang untuk ekspansi.
- Lingkungan terinspirasi oleh kepadatan permukiman dan lalu lintas kawasan Babakan Raya, Babakan Tengah, dan Babakan Lebak di Dramaga. Tidak menyalin denah atau identitas nyata secara literal.
- Kos Bone berada dalam satu kawasan, dengan bangunan putra dan putri terpisah serta pemilik fiktif Ibu Chaca.
- Pemain membuat karakter di awal. Pemilihan karakter laki-laki/perempuan menentukan gedung dan teman kos, dengan halaman bersama.
- Teman kos tinggal, beraktivitas, dan berinteraksi di gedung yang relevan. Dunia ditargetkan hidup, bukan sekadar latar.
- Mata kuliah nantinya memiliki aktivitas yang dikerjakan pemain (mis. soal, proyek, tugas praktikum) dan memengaruhi nilai. Ini adalah sistem fiktif dan tidak menyalin aturan akademik universitas nyata.
- Referensi rasa interaksi simulator (mis. Warung Life Simulator) adalah inspirasi prinsip gameplay, bukan aset atau reproduksi game.

**Diimplementasikan pada P1:** character creator dengan nama, gender, model rambut, warna rambut/kulit/baju; model 3D asli dari Blender (mesh modular dengan pivot, bukan rig skeletal final); gedung terpisah yang diakses melalui pintu sebagai zona interior; Ibu Chaca; Dika/Reza/Nisa/Sela; arus motor dan pedestrian latar; material bertekstur dan normal map; gerakan terhaluskan; tutorial mengambil buku dari koper dan menaruh pada meja; save jalur karakter dan mémori hubungan.

**Sementara:** nama teman kos, karakter wajah/proporsi, jenis dan warna aset, layout Kos Bone, tingkat kepadatan arus, uang awal, waktu aktivitas. Detail pengalaman masih perlu playtest pengguna dan profil perangkat.

**Belum dibangun:** gameplay tugas akademik berbobot nilai, kampus, romansa, animasi karakter final, navigasi sosial NPC penuh, part-time dengan interaksi fisik, audio, dan ekspor HP/PC standalone. P1 merupakan bagian awal roadmap; setiap peningkatan akan diprioritaskan menurut temuan playtest.

**Prinsip kualitas:** depth before breadth. Hubungan komunitas, identitas dunia, pergerakan, kontrol dan feedback permainan harus terasa menyenangkan sebelum memperluas peta. Hindari tampilan generik; buat aset dan tata lingkungan orisinal dengan detail keseharian lokal.

- v0.3: menerima Kos Bone dan Ibu Chaca; memilih pembangunan satu kawasan terlebih dahulu; mendefinisikan gedung, teman kos berdasarkan karakter, kepadatan lingkungan, creator, serta status sistem akademik.
