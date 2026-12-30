# LIVING TOGETHER

Game simulasi kehidupan pasangan dewasa di apartemen 3D, proyek Godot baru yang terpisah dari Unity.

**Versi 0.2.0 — preview peningkatan visual dan interaksi**, belum versi final.

- Android landscape, renderer Compatibility, target 30 FPS dan maksimum 200 MB.
- Dual POV cowok/cewek, input nama pemain dan pasangan.
- Intro pendekatan, pilihan dialog, game over/checkpoint; Love 40 untuk serumah, 150 menikah, 250 rencana keluarga.
- Aktivitas melalui tombol sisi layar, bukan joystick atau tap furnitur.
- Apartemen isometrik dan lokasi pantai terpisah; karakter 3D anime-stylized dengan proporsi, rambut, wajah, mata berkedip, ekspresi, anggota tubuh artikulasi, serta variasi siluet pakaian.
- Aksi bercabang dengan dialog dan animasi khusus: berbicara, berjalan, memasak, bekerja, berpelukan, ciuman, tidur/berpelukan, serta kencan pantai. Potret bust 3D mengikuti pose dan ekspresi adegan.
- Rutinitas, hari/jam, Love Point, uang, energi/lapar, belanja, inventory, kegiatan rumah, pakaian, rencana keluarga fiktif, simpan lokal.
- Developer Studio tersembunyi (ketuk judul 10 kali), PIN lokal dengan batas percobaan dan opsi ganti PIN. Ini hanya kunci fitur game, bukan keamanan akun; kode game publik.
- Tidak ada iklan, pembelian wajib, musik atau audio adegan. Efek klik original.

## APK Android
Otomatis dibangun oleh workflow **Build Android APK** saat kode berubah. Jika build dan publish lulus, APK bisa ditemukan di [Releases](../../releases/latest) dengan nama `LIVING-TOGETHER.apk`. Build debug-signed untuk pengujian, bukan paket Play Store. Tanda tangan debug CI bisa berbeda antar build.

## Tes lokal
```sh
godot --headless --editor --import --quit
XDG_DATA_HOME=/tmp/living-together-test godot --headless --path . -- --self-test
```

## Batasan preview
Karakter saat ini merupakan model prosedural anime-stylized, belum setara model anime semi-realistis/ultra-realistis buatan artist 3D. Potret adegan adalah render bust 3D dari model yang sama, bukan ilustrasi lukis final. Variasi pakaian masih berbasis mesh dan material sederhana. Navigasi scripted menggunakan waypoint dan belum diuji untuk semua clipping. Sistem keluarga bersifat fiktif dan bukan informasi medis. Ukuran APK dan FPS di POCO M3 belum diukur; wajib diuji di perangkat sebelum dianggap siap. Perlu aset final serta pengujian visual/perangkat sebelum game dinyatakan selesai.
