# Empat Tahun: arah visual sementara

**Tujuan:** karakter stylized 3D dengan proporsi manusia, ekspresi terbaca, outfit mahasiswa Indonesia, dan lingkungan padat yang terlihat dihuni. Bukan photorealistic; bukan reproduksi game lain.

## Karakter
- P1: dua mesh dasar Blender modular untuk pengujian variasi, silhouette, pivot anatomis dan pembacaan tampilan dari kamera third person.
- Tahap berikutnya: model-sheet final (depan/samping/belakang, wajah, kostum, atribut), perbedaan siluet serta usia masing-masing NPC, UV & tekstur kain, skeletal rig, skinning tanpa sambungan terlihat, animasi idle/jalan/lari/transisi dan interaksi.
- Customizer: varian pakaian, rambut, warna kulit, nama, dan gender. Gender menentukan gedung dan teman kos, bukan nilai akademik atau kemampuan karakter.
- Preview Blender yang disertakan merupakan kajian mesh aktual, bukan screenshot game.

## Environment
- Referensi kawasan Dramaga: frontage yang padat, gang, kios, jemuran, pohon tropis, motor, drainase, kabel, pagar, bangunan beragam. Susunan, merek, karakter, dan cerita dibuat fiktif.
- P1 memastikan dua gedung kos, halaman komunikasi, kamar, lorong, warteg, warung, kios, lalu lintas dan pedestrian.
- Material asli: aspal, plaster, paving, genteng, seng, kayu, ubin dan bata; base color dan normal map sederhana dengan palet natural hangat. Hindari setiap permukaan memakai warna solid yang seragam.
- Produksi lanjutan: modular mesh detail, lower-spec material options, variasi tampilan, atmosfir hujan dan malam, dan optimasi draw calls/LOD. Shadow/normal map tidak boleh membuat HP terlalu berat; ukur perangkat.

## Kualitas dan verifikasi
- Tes kontrol PC dan sentuh, akses pintu, keterbacaan UI, collider serta perilaku NPC.
- Pemeriksaan visual langsung screenshot game pada PC dan Android sebelum menetapkan standar visual final. Saat ini baru model Blender dirender; runtime engine diuji headless.
