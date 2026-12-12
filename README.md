# Tea Time POS Mobile

Aplikasi kasir internal berbasis Flutter untuk Android dan web. Kasir memilih produk, meninjau keranjang, dan mengonfirmasi pembayaran. Owner mengelola katalog, bahan, resep, HPP, persediaan, dan keuangan sesuai izin profil. Seluruh data bisnis berasal dari REST API `tea-time-pos-api`; tidak ada data demo di runtime.

Tampilan mengikuti lima board final di `docs/design-references/`. Screenshot verifikasi live ada di `docs/ui-review/`.

## Prasyarat

1. Backend production berjalan di `https://tea-time-pos-api.onrender.com`; untuk pengembangan lokal, backend Express dapat berjalan di `http://127.0.0.1:3000`.
2. Endpoint `GET /api/v1/health` mengembalikan `status: ok` dan `database: ok`.
3. Akun Supabase Auth aktif dengan profil di tabel `profiles`.

Tidak ada file konfigurasi wajib untuk `flutter run`. Aplikasi membawa nilai publik default:

- Build release (APK/AAB): `https://tea-time-pos-api.onrender.com/api/v1`.
- Debug Chrome/desktop: `http://127.0.0.1:3000/api/v1`.
- Debug Android Emulator: `http://10.0.2.2:3000/api/v1` dipilih otomatis saat target Android non-web.
- `SUPABASE_URL` dan `SUPABASE_ANON_KEY` proyek Tea Time.

Nilai tersebut adalah konfigurasi client publik. Jangan pernah menaruh service-role key, JWT secret, atau password database di repo frontend. Untuk environment lain, timpa nilainya:

```powershell
flutter run --dart-define=API_BASE_URL=https://api.example/api/v1
flutter run --dart-define-from-file=.env.staging.json
```

File `.env.staging.json` bersifat opsional dan tidak di-commit:

```json
{
  "API_BASE_URL": "http://127.0.0.1:3000/api/v1",
  "SUPABASE_URL": "https://PROJECT_REF.supabase.co",
  "SUPABASE_ANON_KEY": "PUBLIC_KEY"
}
```

## Menjalankan aplikasi

### Chrome / desktop

```powershell
flutter pub get
flutter run
```

Tanpa argumen tambahan, aplikasi langsung memakai backend live default. Untuk memilih Chrome secara eksplisit gunakan `flutter run -d chrome`, atau jalankan launcher:

```powershell
.\run_live.ps1 -Device chrome
```

Konfigurasi Run and Debug VS Code **Tea Time — Chrome (Live API)** juga tidak memerlukan parameter tambahan.

### Android Emulator

Default otomatis memakai `10.0.2.2`, jadi emulator dapat dijalankan tanpa file env:

```powershell
flutter run -d <emulator-id>
```

Untuk mengganti alamat secara eksplisit:

```powershell
# .env.android.json
# { "API_BASE_URL": "http://10.0.2.2:3000/api/v1", ... }
flutter run -d <emulator-id> --dart-define-from-file=.env.android.json
```

Lihat ID perangkat dengan `flutter devices`. Konfigurasi VS Code **Tea Time — Android (Live API)** memakai perangkat Android yang dipilih di status bar.

### Backend production Render

Build release otomatis memakai backend Render. Untuk menjalankan debug terhadap production tanpa USB maupun ADB reverse:

```powershell
.\run_live.ps1 -Production -Device chrome
.\run_live.ps1 -Production -Device <emulator-id>
```

Health check production: `https://tea-time-pos-api.onrender.com/api/v1/health`.

Request remote memakai timeout 90 detik dan koneksi 30 detik untuk menyerap cold start Render Free. Tidak ada retry otomatis untuk request mutasi; checkout menyimpan intent dan mengirim ulang `Idempotency-Key` yang sama sehingga transaksi tidak tercatat dua kali.

### Perangkat Android Fisik

Untuk memakai backend lokal di port 3000, hubungkan ponsel melalui USB dan aktifkan USB debugging. Gunakan ID dari `adb devices`. Skrip berikut memasang ulang penerusan port ADB dan menjalankan aplikasi debug dengan alamat loopback ponsel.

```powershell
adb devices
.\run_live.ps1 -Usb -Device <device-id>
```

Untuk APK release, API default sudah memakai backend Render HTTPS sehingga tidak perlu file env. Override hanya diperlukan untuk backend lain.

```powershell
flutter build apk --release
```

APK berada di `build/app/outputs/flutter-apk/app-release.apk`. Untuk ukuran lebih kecil, gunakan `--split-per-abi`.

## Alur startup

`Splash → validasi konfigurasi → inisialisasi Supabase → health check backend → cek sesi → Login atau Dashboard.`

- Konfigurasi tidak lengkap menampilkan pesan `Konfigurasi layanan belum lengkap`.
- Backend tidak dapat dijangkau menampilkan error state dengan tombol **Coba lagi**.
- Database kosong menampilkan empty state di setiap daftar; tidak ada fallback ke data lokal.
- Sesi dipulihkan dari secure storage dan diverifikasi ulang melalui `GET /me`.

## Akun uji

Tiga akun Supabase Auth telah diprovisikan untuk pengujian peran:

| Peran | Email |
|---|---|
| Owner | `owner@teatime.id` |
| Kasir | `kasir@teatime.id` |
| Finance | `finance@teatime.id` |

Kata sandi dibagikan melalui kanal privat dan tidak disimpan di repository. Ganti kata sandi sebelum penggunaan produksi.

## Pengujian

```powershell
flutter analyze
flutter test
```

Tes live opt-in memakai akun Supabase asli dan backend yang sedang berjalan:

```powershell
$env:TEATIME_OWNER_EMAIL='owner@teatime.id'
$env:TEATIME_OWNER_PASSWORD='<kata-sandi>'
$env:TEATIME_CASHIER_EMAIL='kasir@teatime.id'
$env:TEATIME_CASHIER_PASSWORD='<kata-sandi>'
$env:TEATIME_FINANCE_EMAIL='finance@teatime.id'
$env:TEATIME_FINANCE_PASSWORD='<kata-sandi>'
flutter test test/live_backend_test.dart
```

Tanpa variabel tersebut, tes live dilewati sehingga `flutter test` tetap hermetis. Tes checkout dan replay idempotent dijalankan terhadap router Express dengan database PGlite terisolasi di `test/backend_integration_test.dart`.

## Arsitektur

- `lib/main.dart` — bootstrap, validasi konfigurasi, inisialisasi Supabase, health check, session gate.
- `lib/session.dart` — login Supabase, profil, logout.
- `lib/backend_api.dart` — pemetaan kontrak Express `/api/v1`.
- `lib/workspace.dart` — bottom navigation dan lazy tab.
- `lib/ui/tea_design.dart` — token warna, tema, komponen bersama.
- `test/support/mock_api.dart` — fixture sintetis khusus pengujian widget, tidak diimpor runtime.

Provider menyimpan keranjang. Sesi dan intent pembayaran tertunda disimpan di secure storage. Checkout memakai `Idempotency-Key` dan hasil final selalu berasal dari server.

| Area | Modul |
|---|---|
| Akun | Login, "Ingat saya", pemulihan sesi, profil, logout |
| Penjualan | Katalog, keranjang, KTM, tunai/QRIS/transfer, retry idempotent, nota, riwayat, void |
| Master dan biaya | Produk, bahan, resep, HPP, simulasi harga |
| Keuangan | Kas, buku kas, modal, pengeluaran, laba rugi, arus kas, laporan penjualan |
| Operasi | Persediaan, mutasi stok, pembelian, produksi, anggota, ekspor CSV/JSON |

## Status verifikasi

- `flutter analyze` bersih dan `flutter test` lulus (52 test, 6 tes live dilewati tanpa kredensial).
- Health Render: `status: ok`, `database: ok`.
- APK release dipasang di emulator tanpa ADB reverse dan mencapai layar login production. Screenshot: `docs/ui-review/render-release-login.png`.
- Tes live dengan akun nyata belum dijalankan pada sesi ini karena kredensial tidak diberikan; jalur API tetap dicakup `backend_integration_test` dengan Express + PGlite.
- Database bisnis masih kosong: belum ada produk, bahan, akun kas, saldo awal, atau transaksi. Isi master data melalui aplikasi sebelum go-live.
- Koneksi backend dan startup hingga layar login telah diuji pada HP Android fisik melalui USB. Alur transaksi dan printer thermal pada perangkat fisik masih perlu diuji.

[Panduan pengguna](docs/GUIDE.md) · [Kontrak API](docs/API_CONTRACT.md) · [Pedoman UI](docs/UI_GUIDELINES.md) · [Handoff](docs/HANDOFF.md) · [Pengujian](docs/TESTING.md)
