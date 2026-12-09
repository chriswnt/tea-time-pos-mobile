# Tea Time POS Mobile

Aplikasi kasir internal berbasis Flutter untuk Android. Kasir memilih produk, meninjau keranjang dan mengonfirmasi pembayaran. Owner mengelola katalog, bahan, resep, HPP dan pengeluaran sesuai izin profil. Pengelola repo: chriswnt.

## Menjalankan aplikasi

Siapkan Flutter dengan Dart 3.13.2 atau kompatibel, Android SDK, dan emulator atau perangkat dengan USB debugging. Jalankan dari direktori proyek.

```sh
flutter pub get
flutter run --dart-define=DEV_MOCK=true
```

Mode pengembangan menyediakan katalog sintetis, CRUD produk dalam memori, pencarian, keranjang dan ringkasan kosong. Perubahan hilang saat aplikasi dimulai ulang. Pembayaran demo dinonaktifkan. Flag preview hanya berlaku pada debug build.

Untuk koneksi layanan, buat file lokal yang diabaikan Git bernama `.env.staging.json`. Isi tiga nilai publik `API_BASE_URL`, `SUPABASE_URL`, dan `SUPABASE_ANON_KEY`. Base URL bisnis harus mencakup prefix versi. Gunakan kunci publishable Supabase khusus aplikasi klien.

```sh
flutter run --dart-define-from-file=.env.staging.json
flutter analyze
flutter test
flutter build apk --release --dart-define-from-file=.env.staging.json
```

APK berada di `build/app/outputs/flutter-apk/app-release.apk`. Build tanpa konfigurasi membuka layar penyiapan. Template Android saat ini memakai debug signing untuk build lokal. Distribusi produksi memerlukan signing milik owner.

## Arsitektur dan cakupan

Supabase Auth menangani login dan pembaruan sesi. Sesi dan permintaan pembayaran tertunda disimpan menggunakan penyimpanan aman platform. Client REST mengirim Bearer token ke API bisnis. Provider menyimpan keranjang selama perpindahan tab. Transaksi dikonfirmasi dari respons server. Modul baca P1 tampil mengikuti feature flag dan izin.

| Area | Tersedia di frontend |
|---|---|
| Akun dan akses | Login, pemulihan sesi, profil, pencabutan izin dan keluar |
| Penjualan | Katalog, keranjang, diskon KTM terkonfigurasi, tunai, QRIS/transfer terkonfirmasi, retry idempotent, nota, riwayat, void |
| Master dan biaya | CRUD produk/bahan, detail produk, draf dan versi resep, kalkulasi/persetujuan HPP, simulasi harga |
| Keuangan | Draf dan pembalikan pengeluaran, kategori dari profil, filter periode, ringkasan penjualan, tren, produk terlaris dan metode pembayaran |
| Operasi | Saldo dan mutasi stok, hitung fisik, draf pembelian, draf dan posting produksi, kontribusi modal, anggota, buku kas, serta laporan laba rugi dan arus kas sesuai konfigurasi server |

Integrasi staging, transaksi antarledger, persetujuan owner dan instalasi perangkat fisik belum diverifikasi. Lihat rincian skenario dan keterbatasan dalam [catatan pengujian](docs/TESTING.md). Kontrak backend pendamping `tea-time-pos-api` masih memerlukan pencocokan. [Pemetaan API](docs/API_CONTRACT.md)

## Tampilan kasir

APK release lokal berhasil dipasang dan dibuka di emulator Android 35. [Layar awal Android](docs/android-setup.png)

Tangkapan widget Flutter pada viewport 390 dp menggunakan katalog sintetis. [Buka gambar](docs/catalog-demo.png)

![Halaman kasir dengan pencarian, pengatur jumlah dan keranjang](docs/catalog-demo.png)

[Panduan kasir dan owner](docs/GUIDE.md) · [Pedoman UI](docs/UI_GUIDELINES.md)



