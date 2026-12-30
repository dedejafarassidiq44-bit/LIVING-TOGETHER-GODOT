# LIVING TOGETHER

Game simulasi kehidupan pasangan dewasa di apartemen 3D, proyek Godot baru yang terpisah dari Unity.

**Versi 0.1.0 — preview**, bukan versi visual final.

- Android landscape, renderer Compatibility, target 30 FPS dan maksimum 200 MB.
- Dual POV cowok/cewek, input nama pemain dan pasangan.
- Intro pendekatan, pilihan dialog, game over/checkpoint; Love 40 untuk serumah, 150 menikah, 250 rencana keluarga.
- Aktivitas melalui tombol sisi layar, bukan joystick atau tap furnitur.
- Apartemen isometrik, model karakter 3D sementara dengan animasi prosedural, kedipan, pakaian preview dan satu potret 3D pembicara.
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
Model dan furnitur procedural 3D masih placeholder, bukan anime ultra-realistis; ilustrasi final adegan romantis belum tersedia. Dialog dan jadwal masih terbatas. Pakaian saat ini variasi material dan potongan sederhana; pantai belum memiliki skenario. Navigasi scripted menggunakan waypoint dan belum diuji untuk semua clipping. Sistem keluarga bersifat fiktif dan bukan informasi medis. Ukuran APK dan FPS di POCO M3 belum diukur. Background asli/referensi visual pengguna tidak tersedia dalam sesi ini. Perlu aset final serta pengujian visual/perangkat sebelum game dinyatakan selesai.
