# EMPAT TAHUN — P3: Babakan yang Hidup
Source project Godot 4.8. Original Indonesian student-life simulation, development build.

## Menjalankan
1. Clone repository ke folder lokal dengan GitHub Desktop atau Git (jika menggunakan ZIP awal, ekstrak terlebih dahulu).
2. Buka Godot 4.8 dan pilih **Import**. Pilih `project.godot` di root folder proyek.
3. Import assets; tekan **F5 / Run Project**.
4. Pilih **Buat karakter & mulai**. Atur nama, laki-laki/perempuan, warna kulit, potongan/warna rambut, warna baju, dan anggaran mingguan (ketat, seimbang, longgar). Model dapat diputar di preview.
5. Mulai, temui **Ibu Chaca** di halaman Kos Bone, lalu masuk ke gedung yang sesuai. Ambil buku dari koper, berjalan ke meja kamar, dan letakkan buku. Buka agenda, makan di warteg, ngobrol dengan teman kos, dan coba part-time.
6. Tidur di tempat tidur setelah misi awal lengkap untuk pindah hari.
7. Ke gerbang utara untuk memasuki Institut Buitenzorg (preview PKU), temui dosen untuk latihan; kunjungi toko/UMKM, beli pakaian, dan buka jurnal relasi.
8. Anggaran mingguan diperbarui hari ke-8, ke-15, dan seterusnya.

## Alur pengembangan Git
- Branch utama: `main`; baseline P1 ditandai dengan tag `v0.1-p1`; P2 ditandai dengan `v0.2-p2`.
- Sebelum menguji revisi, simpan perubahan di Godot, lalu Fetch/Pull origin di GitHub Desktop ketika repository remote sudah tersambung. Godot akan mengimpor ulang aset yang berubah.
- Bila mengubah proyek, commit perubahan terlebih dahulu dan sinkronkan sebelum meneruskan pekerjaan. Jika ada konflik, jangan menimpa file secara paksa.
- Cache `.godot/`, hasil export, dan credential lokal tidak disimpan di Git. File sumber, model, tekstur, UID dan konfigurasi import disimpan.
- Source ini dapat digunakan tanpa GitHub; koneksi remote diperlukan untuk berbagi revisi antarperangkat.

## Kontrol
- WASD/panah: jalan; Shift: bergerak lebih cepat.
- Tahan klik kanan dan geser: kamera; scroll: jarak kamera.
- E / Interaksi: berinteraksi dengan NPC, pintu, atau objek terdekat.
- M / Agenda: agenda kampus; R / Relasi: jurnal relasi; Esc / Menu: jeda, save/load.
- T: mode kontrol HP. Untuk layar sentuh landscape, geser area bawah kiri untuk bergerak, sisi kanan untuk kamera, dan gunakan tombol interaksi.

## Fitur baru P3
- 19 karakter bernama dengan rupa, bentuk tubuh, gaya pakaian, rambut, aksesori dan biografi yang berbeda; model khusus Chaca. Tiga basis Blender orisinal, modular.
- Identitas visual earth tones, fasad toko dan plang berkarakter, deret 4 pedagang yang rapat dengan produk berbeda, jalan 6,2 meter + pedestrian 1,9 meter tiap sisi, lingkungan belakang dan siluet bukit.
- Alfamada hijau dan Indoapril merah-kuning dengan desain fiktif dan keranjang belanja; Sela Sandang dengan tujuh pakaian berbayar dan kaos awal.
- Collision pada struktur, furniture besar, karakter dan kendaraan; karakter berjalan dengan collision-aware camera, buku melekat pada forearm dan berpindah dari koper ke meja.
- Cuaca terjadwal, perubahan cahaya dan langit, partikel hujan lokal. Jurnal relasi, biografi, dan batas kenaikan harian. Font dialog 25 px, tombol 52 px, opsi 21 px.
- Preview PKU dengan dua dosen dan satu mentor: latihan 3 soal, umpan balik, poin akademik, dan skor yang tersimpan; sekali per hari. Tema semester/orientasi/kelulusan belum selesai.
- Anggaran awal/mingguan dengan pilihan Rp180.000, Rp350.000 atau Rp600.000; pilihan tidak mengubah atribut dasar karakter. Kos/kuliah dianggap telah dibayar selama prolog.
- Save P3 v4 menyimpan fitur terbaru, migrasi v2/v3 dari P1/P2; posisi lama kembali ke titik aman. File lama dipertahankan; simpanan lama yang ada di folder user data P1/P2 dicari juga.
- Detail: [P3 design](docs/P3_DESIGN.md) · [69 automated test results](docs/TEST_REPORT_P3.md) · [character lineup render](art_source/p3_character_lineup.png).

## Fitur P2 yang dipertahankan
- Energi, kenyang, dan hidrasi; kebutuhan berkurang berdasarkan waktu simulasi. Kondisi rendah memengaruhi ekspresi dan kecepatan gerak. Angka merupakan balancing awal, bukan nilai final.
- Warteg Ratna: pilih nasi, lauk, sayur, dan minuman. Total rupiah dan pemulihan kebutuhan dihitung sesuai pilihan. Minuman/kenyang dibatasi maksimum 100.
- Warung Madura: keranjang belanja dengan kuantitas, air mineral, roti, susu, biskuit, poster dan karpet. Buka Tas untuk menggunakan konsumsi.
- Bimo Elektronik: lampu meja, kipas meja, jam dinding. Buka dekorasi di kamar atau via Tas saat berada di gedung kos sendiri. Barang yang dipasang dan disimpan tetap milik pemain.
- Plang dipasang pada fasad, tiang atau kusen; font DejaVu Sans Condensed Bold dibundel dengan lisensi. NPC hanya menampilkan nama pada nameplate.
- Atap solid, pintu utama, daun pintu kamar terbuka, lampu interior. Kamera dipendekkan di dalam ruangan.
- Sembilan preset wajah NPC, variasi proporsi, rambut, warna, gerak lebih bertahap dan blink; animasi modular, bukan rig produksi.
- Mode grafis hemat (default pada platform mobile) menonaktifkan shadow matahari dan normal map, membatasi motor/pejalan kaki tampak, menargetkan batas 30 FPS. Menu dapat mengubahnya.
- Save P2 menyimpan barang, dekorasi, kebutuhan dan pengaturan grafis. Save P1 v2 dapat dimuat jika P2 belum memiliki simpanan; tidak menimpa file lama.

## Baseline P1 (perubahan dari P0)
- Nama kawasan kos: **Kos Bone**; pemilik: **Ibu Chaca** (karakter fiktif).
- Dua gedung dalam satu kompleks: putra dan putri. Akses kamar/gedung mengikuti gender yang dipilih. Kedua eksterior dibuat di kawasan bersama, interior dimuat sebagai zona terpisah dengan interaksi pintu.
- Empat teman kos: Dika & Reza pada gedung putra; Nisa & Sela pada gedung putri. Semua mempunyai rutinitas sederhana dan ingatan percakapan. Mereka belum menjadi karakter final.
- Character creator: dua basis mesh 3D orisinal Blender, variasi nama, skin, tiga gaya rambut, tiga warna rambut, lima warna pakaian, preview rotasi. Nama dan pilihan tersimpan.
- 8 material bertekstur plus normal map procedural asli; cahaya matahari dan bayangan; eksterior rapat, gang, ruko, kios, motor parkir, pagar serta kabel.
- 8 motor berjalan pada sistem lajur sederhana; sebagian muncul sesuai jam sibuk; kendaraan melambat dekat pemain. 4 pejalan kaki latar; jumlah aktif mengikuti jam. **Tidak ada simulasi tabrakan/kerusakan kendaraan.**
- Model bergerak melalui hierarki pivot, smoothed acceleration/deceleration, kamera lebih dekat dan collision-aware. Belum full skeletal skinning atau animasi produksi.
- Tutorial fisik mengambil dan membawa buku ke meja. Pekerjaan warteg masih menggunakan mini-game dialog awal P0.
- Save/load P1 terpisah dari P0, sehingga tidak menimpa save prototype sebelumnya.

## Keterbatasan build P3
- Build ini merupakan iterasi menuju art direction stylized, bukan desain karakter final. Detail wajah, pakaian, deformasi, rigging dan animasi masih memerlukan revisi artistik.
- Meski bangunan diberi tekstur dan layout lebih padat, pencahayaan dan performa belum diperiksa pada permainan grafis langsung; mesin pengembangan hanya dapat melakukan uji headless.
- NPC memakai rute koridor dan penghalusan gerak, berhenti dekat pemain; belum memakai navigation mesh, avoidance antarseluruh NPC, interaksi sosial penuh atau animasi skeletal produksi. Variasi wajah berasal dari tiga basis mesh dengan 19 preset; ekspresi perlu visual playtest.
- Kontrol sentuh dan layout landscape diuji sintetis, belum di HP fisik. Mode hemat tidak menjamin 30 FPS; belum ada benchmark GPU/RAM pada Android atau iOS. Export template tidak tersedia, jadi bukan EXE/APK/IPA.
- Pekerjaan part-time fisik, perkuliahan penuh, orientasi aktif, romansa, organisasi dan kelulusan belum selesai. Preview area kampus serta latihan PKU sudah tersedia.
- Indoapril/Alfamada adalah toko fiktif yang sudah bisa dikunjungi untuk belanja melalui dialog; nama dan identitas visual tetap perlu evaluasi sebelum rilis.
- Tidak ada audio/music dalam build ini. 

## Struktur
- `scripts/` — sistem game, creator, NPC, player, world, HUD.
- `assets/characters/{male_p3,female_p3,chaca_p3}.glb` — model modular orisinal yang dipakai di game. Model lama dipertahankan untuk baseline.
- `art_source/p3_character_lineup.blend` + `.png` — source Blender P3 dan render studi karakter, bukan screenshot game.
- `assets/textures/` — 8 pasang base-color dan normal map procedural.
- `art_source/character_study.blend` — sumber kajian model Blender (bukan file game; diabaikan saat import).
- `art_source/character_study.png` — render kajian Blender, bukan screenshot game.
- `tools/` — generator mesh dan tekstur, dapat direproduksi dengan Blender/Python (tidak diperlukan saat bermain).
- `docs/` — GDD, art direction dan hasil uji.

## Uji developer
Setelah import: `godot --headless --path . -- --self-test`.
Pemeriksaan menguji kedua jalur kos, creator, navigasi, interaksi buku, kebutuhan, keranjang, harga, inventaris, dekorasi, migrasi save, grafis hemat dan touch sintetis. Lihat `docs/TEST_REPORT_P2.md`.
