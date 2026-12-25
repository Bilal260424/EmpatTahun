# P3 — Babakan yang hidup
25 Desember 2026 · development build Empat Tahun

## Arah artistik
Identitas **ilustrasi 3D keseharian Bogor**: terracotta, krem kertas, hijau lumut, aspal arang, dan biru kelabu. Warna ramai disimpan untuk aksen ruko, kemasan, dan pakaian, bukan semua bidang. Siluet manusia, fasad, barang dagangan, dan tata letak menjadi pembeda. Dunia fiktif terinspirasi kawasan kos padat sekitar Dramaga, bukan replika peta, merek, atau institusi nyata. Alfamada memakai aksen hijau/kuning redup; Indoapril merah/kuning. Keduanya memakai tipografi dan plang desain sendiri, bukan logo minimarket nyata.

Tiga basis model sumber Blender (putra, putri, Chaca), enam rambut, sembilan jenis pakaian termasuk apron NPC, aksesori modular, 19 preset wajah dan proporsi. Chaca adalah pengusaha kos muda, modis, hangat, dan komunikatif: blouse oker, sanggul, tas selempang, aksesori emas, jam tangan. Ini interpretasi deskripsi fiktif, bukan kemiripan wajah pasangan Bilal. Karakter menggunakan pivot articular; deformasi skeletal, ekspresi artistik, animasi berjalan dan pose tangan perlu polish produksi. Preview model: art_source/p3_character_lineup.png (render Blender, bukan screenshot Godot). Source: art_source/p3_character_lineup.blend dan tools/build_characters_p3.py.

## Ruang dan gameplay
- Jalan kendaraan 6,2 m, jalur pedestrian 1,9 m di masing-masing sisi; halaman Kos Bone, dua gedung dorm, ruko, deret 4 pedagang berjarak 2,5 m (gorengan, kopi, buah, bakso), kios elektronik, toko pakaian dan minimarket.
- Langit prosedural, pergantian cahaya pagi–siang–senja–malam, hujan dan awan terjadwal per hari, latar siluet perbukitan dan rumah; cuaca bukan layanan cuaca dunia nyata.
- Body collision pemain, warga, kendaraan dan objek solid. Interaksi menggunakan jarak dan garis pandang. Props dekoratif kecil boleh non-solid. Benda diambil dari koper, melekat ke forearm, dipindah ke meja.
- Jurnal relasi berisi kenalan yang sudah ditemukan, biografi, tingkat relasi dan progres 0–100. Peningkatan dibatasi 12/hari/NPC. Interaksi/layanan menambah relasi; belum ada romansa, konflik, cutscene, hadiah, atau percabangan cerita.
- Sela Sandang menjual tujuh pakaian berbayar selain kaos awal. Pakaian tersimpan dan dapat diganti lewat Tas → Lemari pakaian. Pembelian memengaruhi anggaran; baju tidak otomatis menentukan kemampuan atau relasi.
- PKU preview di gerbang utara: Dr. Maya (dosen), Pak Arga (pembimbing), Kak Fikri (mentor). Latihan 3 soal, skor, poin akademik, waktu, kebutuhan dan umpan balik; sekali per hari. Belum merupakan kuliah/kurikulum atau IPK final. Orientasi Hari 8 masih penanda naratif.
- Kebutuhan lapar/haus/energi, dekorasi kamar, kerja shift warteg dan save sebelumnya tetap ada.
- Pilihan uang saku mingguan: ketat Rp180.000, seimbang Rp350.000, longgar Rp600.000. Semua memiliki karakteristik dasar, akses akademik, kesempatan kerja dan relasi yang sama. Kos dan uang kuliah diasumsikan sudah dibayar selama prolog; pengisian anggaran tiap minggu. Angka contoh untuk balancing, bukan klaim biaya hidup nyata. Save P1/P2 diimpor dengan anggaran seimbang, saldo lama tetap dipertahankan; posisi disetel ke titik aman karena peta berubah. Save asli tidak ditimpa.

## Strategi produk
P3 adalah vertical slice, bukan empat tahun penuh. Prioritaskan pengalaman 7 hari pertama sehingga setiap hari punya pilihan dan konsekuensi:
1. P4: animasi produksi, detail model, interaksi fisik kasir/warung, audio orisinal, NPC avoidance dan playtest layar ponsel. Ukur keterbacaan, navigasi dan waktu masuk kamar pertama.
2. P5: orientasi sebagai event, jadwal dan kelas aktif, tugas/ujian yang variatif dan konsekuensi akademik; misi berorganisasi dengan tanggung jawab dan jadwal rapat. Tambahkan event tematik teman kos.
3. P6: semester dan pemilihan departemen, magang, beasiswa/bantuan, uang sewa, tempat kerja tambahan, relasi dengan batas dan consent. Kelulusan bercabang dari akademik, pengalaman, hubungan, kesejahteraan, dan keputusan, bukan satu skor moral.
4. Ekspansi hanya setelah loop hari pertama–minggu pertama enak dimainkan. Hindari pay-to-win dan menjual kemampuan akademik/keuangan karakter dengan uang nyata. Tidak memerlukan pembayaran pada build pengembangan.
