# EMPAT TAHUN — P1: Kos Bone & Character Creator
Source project Godot 4.8. Original Indonesian student-life simulation, development build.

## Menjalankan
1. Clone repository ke folder lokal dengan GitHub Desktop atau Git (jika menggunakan ZIP awal, ekstrak terlebih dahulu).
2. Buka Godot 4.8 dan pilih **Import**. Pilih `project.godot` di root folder proyek.
3. Import assets; tekan **F5 / Run Project**.
4. Pilih **Buat karakter & mulai**. Atur nama, laki-laki/perempuan, warna kulit, potongan/warna rambut, dan warna baju. Model dapat diputar di preview.
5. Mulai, temui **Ibu Chaca** di halaman Kos Bone, lalu masuk ke gedung yang sesuai. Ambil buku dari koper, berjalan ke meja kamar, dan letakkan buku. Buka agenda, makan di warteg, ngobrol dengan teman kos, dan coba part-time.
6. Tidur di tempat tidur setelah misi awal lengkap untuk pindah hari.

## Alur pengembangan Git
- Branch utama: `main`; versi P1 ditandai dengan tag `v0.1-p1`.
- Sebelum menguji revisi, simpan perubahan di Godot, lalu Fetch/Pull origin di GitHub Desktop ketika repository remote sudah tersambung. Godot akan mengimpor ulang aset yang berubah.
- Bila mengubah proyek, commit perubahan terlebih dahulu dan sinkronkan sebelum meneruskan pekerjaan. Jika ada konflik, jangan menimpa file secara paksa.
- Cache `.godot/`, hasil export, dan credential lokal tidak disimpan di Git. File sumber, model, tekstur, UID dan konfigurasi import disimpan.
- Source ini dapat digunakan tanpa GitHub; koneksi remote diperlukan untuk berbagi revisi antarperangkat.

## Kontrol
- WASD/panah: jalan; Shift: bergerak lebih cepat.
- Tahan klik kanan dan geser: kamera; scroll: jarak kamera.
- E / Interaksi: berinteraksi dengan NPC, pintu, atau objek terdekat.
- M / Agenda: agenda kampus; Esc / Menu: jeda, save/load.
- T: mode kontrol HP. Untuk layar sentuh landscape, geser area bawah kiri untuk bergerak, sisi kanan untuk kamera, dan gunakan tombol interaksi.

## Yang berubah dari P0
- Nama kawasan kos: **Kos Bone**; pemilik: **Ibu Chaca** (karakter fiktif).
- Dua gedung dalam satu kompleks: putra dan putri. Akses kamar/gedung mengikuti gender yang dipilih. Kedua eksterior dibuat di kawasan bersama, interior dimuat sebagai zona terpisah dengan interaksi pintu.
- Empat teman kos: Dika & Reza pada gedung putra; Nisa & Sela pada gedung putri. Semua mempunyai rutinitas sederhana dan ingatan percakapan. Mereka belum menjadi karakter final.
- Character creator: dua basis mesh 3D orisinal Blender, variasi nama, skin, tiga gaya rambut, tiga warna rambut, lima warna pakaian, preview rotasi. Nama dan pilihan tersimpan.
- 8 material bertekstur plus normal map procedural asli; cahaya matahari dan bayangan; eksterior rapat, gang, ruko, kios, motor parkir, pagar serta kabel.
- 8 motor berjalan pada sistem lajur sederhana; sebagian muncul sesuai jam sibuk; kendaraan melambat dekat pemain. 4 pejalan kaki latar; jumlah aktif mengikuti jam. **Tidak ada simulasi tabrakan/kerusakan kendaraan.**
- Model bergerak melalui hierarki pivot, smoothed acceleration/deceleration, kamera lebih dekat dan collision-aware. Belum full skeletal skinning atau animasi produksi.
- Tutorial fisik mengambil dan membawa buku ke meja. Pekerjaan warteg masih menggunakan mini-game dialog awal P0.
- Save/load P1 terpisah dari P0, sehingga tidak menimpa save prototype sebelumnya.

## Keterbatasan build
- Build ini merupakan iterasi menuju art direction stylized, bukan desain karakter final. Detail wajah, pakaian, deformasi, rigging dan animasi masih memerlukan revisi artistik.
- Meski bangunan diberi tekstur dan layout lebih padat, pencahayaan dan performa belum diperiksa pada permainan grafis langsung; mesin pengembangan hanya dapat melakukan uji headless.
- NPC memiliki rutinitas dan gerak tujuan sederhana, belum menggunakan navigation mesh/AI sosial penuh.
- Kontrol sentuh diuji sintetis, belum di HP fisik. Export template tidak tersedia, jadi bukan EXE/APK/IPA.
- Pekerjaan part-time fisik, mekanik tugas akademik berbobot nilai, area kampus, romansa, dan kelulusan belum dibuat di P1 ini.
- Indoapril/Alfamada hanya fasad toko fiktif, nama dan logo perlu dievaluasi sebelum rilis.
- Tidak ada audio/music dalam build ini. 

## Struktur
- `scripts/` — sistem game, creator, NPC, player, world, HUD.
- `assets/characters/{male,female}.glb` — model modular orisinal yang dipakai di game.
- `assets/textures/` — 8 pasang base-color dan normal map procedural.
- `art_source/character_study.blend` — sumber kajian model Blender (bukan file game; diabaikan saat import).
- `art_source/character_study.png` — render kajian Blender, bukan screenshot game.
- `tools/` — generator mesh dan tekstur, dapat direproduksi dengan Blender/Python (tidak diperlukan saat bermain).
- `docs/` — GDD, art direction dan hasil uji.

## Uji developer
Setelah import: `godot --headless --path . -- --self-test`.
Keseluruhan assertion menguji kedua jalur penempatan kos, pilihan rambut dan warna aktual, UI creator, NPC, interaksi buku, ekonomi, lalu lintas, save/load, transisi hari dan touch sintetis.
