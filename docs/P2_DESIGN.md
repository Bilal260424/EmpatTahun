# Empat Tahun — P2 / Daily life foundation
Status: prototype, revisi berdasarkan arahan Bilal.

## Core loop
Bangun → cek kebutuhan → kegiatan utama/sampingan → transaksi/part-time → bersosialisasi → kembali ke kamar dan atur barang → tidur. Kebutuhan kenyang/hidrasi berkurang seiring waktu aktif dan time skip. Nilai tinggi berarti kebutuhan terpenuhi; <15 menurunkan kecepatan dan dapat menurunkan energi. UI membedakan tiga statistik; tidak ada game over karena satu indikator habis.

## Economy
Warteg: nasi, telur balado, ayam, tempe, sayur, es teh, air putih; pilihan dapat dikombinasikan, harga dan efek dijumlahkan. Pembelian makanan menyelesaikan misi makan, minuman saja tidak. Pemulihan maksimal 100. Warung Madura: makanan/minuman kemasan dan barang dekorasi; kuantitas barang konsumsi 0–5 per transaksi, dekorasi unik. Toko elektronik Bimo buka 09–20; lampu, kipas, jam. Semua harga dan efek masih balancing hipotetis, bukan hasil survei harga Dramaga.

## Room
Slot dekorasi poster, karpet, lampu, kipas, jam; dibeli melalui toko, dapat dipasang/dilepas tanpa membeli ulang. Barang ditampilkan hanya di kamar gedung yang ditetapkan. Penempatan kustom bebas belum dikerjakan. Atap dan pintu fisik, kamera interior yang lebih pendek, cahaya plafon sederhana.

## Art and NPC
Signage fisik dengan teks orientasi tetap, DejaVu Sans Condensed Bold. Nama NPC saja pada label beralas kotak; jarak tampil 4.4 m. Sembilan preset wajah modular, dua model dasar. Gerak NPC dengan percepatan, perlambatan, tujuan koridor dan berhenti bila pemain menghalangi; bukan navmesh produksi. Player memiliki ekspresi netral/senang/lapar/haus/lelah berdasarkan statistik; kedipan dan perubahan parameter mata, alis dan mulut. Ekspresi belum facial rig atau blendshape.

## Mobile-first performance
- GL Compatibility untuk PC dan mobile.
- Batching statis per zona, sel spasial, material: collider disimpan.
- Tidak menambah NPC yang dimunculkan massal; hanya sembilan NPC bernama, satu toko tambahan.
- NPC dan pejalan kaki tersembunyi tidak menjalankan animasi setiap frame.
- Mode Hemat: matikan shadow matahari dan normal maps, 4 motor dan 2 pejalan kaki tampak, cap 30 FPS. Opsi standar mempertahankan pencahayaan awal dan cap 60 FPS.
- UI keranjang dapat digulir pada viewport landscape.
- Belum dilakukan benchmark perangkat nyata; target tahap berikutnya tes Android 4–6 GB RAM, ukur frame time, draw calls, RAM, baterai dan thermal. Target 30 FPS minimum pada perangkat sasaran masih target desain, bukan hasil uji.
- Prioritas berikutnya: rig karakter/animasi yang lebih halus, collision dan navigation map yang kuat, art direction signage/interior review langsung di perangkat, lalu task akademik dan prolog orientasi. Jangan memperluas kampus sebelum vertical slice kos stabil.
