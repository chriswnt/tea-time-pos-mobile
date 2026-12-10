# Tea Time POS Mobile

Aplikasi kasir internal berbasis Flutter untuk Android. Kasir memilih produk, meninjau keranjang dan mengonfirmasi pembayaran. Owner mengelola katalog, bahan, resep, HPP dan pengeluaran sesuai izin profil. Pengelola repo: chriswnt.

Tampilan mengikuti lima board final di `docs/design-references/`. Screenshot hasil emulator ada di `docs/ui-review/`.

## Menjalankan aplikasi

Jalankan dari direktori proyek dengan Chrome atau perangkat Android aktif. Lihat ID perangkat dengan `flutter devices`.

```powershell
flutter pub get
flutter run
```

Dalam debug tanpa konfigurasi layanan, ketuk **Masuk** dengan kredensial demo yang sudah terisi. Kelima tab memakai profil owner dan data sintetis di memori. Backend dan Supabase boleh mati. Untuk memilih perangkat dan memaksa mock meskipun konfigurasi live tersedia:

```powershell
.\run_dev.ps1 -Device chrome
# Ganti emulator-5554 sesuai hasil flutter devices
.\run_dev.ps1 -Device emulator-5554
# Perintah Flutter yang setara
flutter run -d chrome --dart-define=DEV_MOCK=true
```

Di VS Code, pilih perangkat lalu jalankan **Tea Time — Development (Mock)** atau **Tea Time — Development (Live API)** lewat Run and Debug.

Untuk login asli, isi file lokal `.env.staging.json` dengan `API_BASE_URL` (termasuk `/api/v1`), `SUPABASE_URL`, dan `SUPABASE_ANON_KEY` publik. Flutter membaca file hanya jika diberikan melalui `--dart-define-from-file`. Untuk API HTTP lokal saat debug gunakan `localhost` di Chrome atau `10.0.2.2` di emulator Android. Izinkan origin Chrome pada CORS backend. Petunjuk backend Express ada di [kontrak API](docs/API_CONTRACT.md).

```powershell
.\run_live.ps1 -Device chrome
flutter run --debug --dart-define-from-file=.env.staging.json --dart-define=DEV_MOCK=false
flutter analyze
flutter test
flutter build apk --release --dart-define-from-file=.env.staging.json
```

Pemilihan live eksplisit, konfigurasi live parsial, dan build profile/release selalu memerlukan konfigurasi yang valid. Jika layanan live gagal dihubungi, aplikasi tetap dalam mode live.

APK berada di `build/app/outputs/flutter-apk/app-release.apk`. Build release tanpa konfigurasi membuka layar penyiapan. Template Android saat ini memakai debug signing untuk build lokal. Distribusi produksi memerlukan signing milik owner.

## Verifikasi visual

```sh
flutter build apk --debug --dart-define=DEV_MOCK=true
adb -s emulator-5580 install -r build/app/outputs/flutter-apk/app-debug.apk
python tools/ui_review.py "tap=Masuk" cap=02-beranda
python tools/ui_review.py list
```

`tools/ui_review.py` mendukung `tap=<label>`, `type=<teks>`, `back`, `down`, `list`, dan `cap=<nama>`. Atur `ADB_SERIAL` bila perangkat bukan `emulator-5580`.

## Arsitektur dan cakupan

Supabase Auth menangani login dan pembaruan sesi. Sesi dan permintaan pembayaran tertunda disimpan menggunakan penyimpanan aman platform. Client REST mengirim Bearer token ke API bisnis. Provider menyimpan keranjang selama perpindahan tab. Transaksi dikonfirmasi dari respons server. Modul baca P1 tampil mengikuti feature flag dan izin.

| Area | Tersedia di frontend |
|---|---|
| Akun dan akses | Login, "Ingat saya", pemulihan sesi, profil, pencabutan izin dan keluar |
| Penjualan | Katalog, keranjang, diskon KTM, tunai, QRIS/transfer, retry idempotent, nota, bagikan/cetak, riwayat, void |
| Master dan biaya | CRUD produk/bahan, detail produk, draf dan versi resep, kalkulasi/persetujuan HPP, simulasi harga |
| Keuangan | Ringkasan kas, buku kas, modal, draf dan pembalikan pengeluaran, laba rugi, arus kas, laporan penjualan |
| Operasi | Persediaan, mutasi stok, hitung fisik, draf pembelian, draf dan posting produksi, kontribusi modal, anggota |
| Utilitas | Notifikasi, pengaturan usaha (baca), manajemen pengguna (info), ekspor CSV/JSON ke clipboard, bantuan, tentang |

Integrasi staging, transaksi antarledger, persetujuan owner dan instalasi perangkat fisik belum diverifikasi. Lihat rincian skenario dan keterbatasan dalam [catatan pengujian](docs/TESTING.md). Kontrak backend pendamping `tea-time-pos-api` masih memerlukan pencocokan. [Pemetaan API](docs/API_CONTRACT.md)

## Tampilan kasir

APK release lokal berhasil dipasang dan dibuka di emulator Android 35. [Layar awal Android](docs/android-setup.png)

Tangkapan widget Flutter pada viewport 390 dp menggunakan katalog sintetis. [Buka gambar](docs/catalog-demo.png)

![Halaman kasir dengan pencarian, pengatur jumlah dan keranjang](docs/catalog-demo.png)

[Panduan kasir dan owner](docs/GUIDE.md) · [Pedoman UI](docs/UI_GUIDELINES.md) · [Handoff](docs/HANDOFF.md) · [Konteks proyek](docs/PROJECT_CONTEXT.md)
