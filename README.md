# Tea Time POS Mobile

Aplikasi kasir internal berbasis Flutter untuk Android dan web. Kasir memilih produk, meninjau keranjang, dan mengonfirmasi pembayaran. Owner mengelola katalog, bahan, resep, HPP, persediaan, dan keuangan sesuai izin profil. Seluruh data bisnis berasal dari REST API `tea-time-pos-api`; tidak ada data demo di runtime.

Tampilan mengikuti lima board final di `docs/design-references/`. Screenshot verifikasi live ada di `docs/ui-review/`.

## Prasyarat

1. Backend Express berjalan di `http://127.0.0.1:3000` dengan database Supabase yang sudah dimigrasikan.
2. Endpoint `GET /api/v1/health` mengembalikan `status: ok` dan `database: ok`.
3. Akun Supabase Auth aktif dengan profil di tabel `profiles`.

Tidak ada file konfigurasi wajib untuk `flutter run`. Aplikasi membawa nilai publik default:

- Chrome/desktop: `http://127.0.0.1:3000/api/v1`.
- Android Emulator: `http://10.0.2.2:3000/api/v1` dipilih otomatis saat target Android non-web.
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

### Perangkat Android Fisik

Untuk memakai backend lokal di port 3000, hubungkan ponsel melalui USB dan aktifkan USB debugging. Gunakan ID dari `adb devices`. Skrip berikut memasang ulang penerusan port ADB dan menjalankan aplikasi debug dengan alamat loopback ponsel.

```powershell
adb devices
.\run_live.ps1 -Usb -Device <device-id>
```

Untuk APK release, isi `API_BASE_URL` dengan URL backend HTTPS yang dapat dijangkau ponsel.

```powershell
flutter build apk --release --dart-define-from-file=.env.device.json
```

APK berada di `build/app/outputs/flutter-apk/app-release.apk`.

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

- `flutter analyze` bersih dan `flutter test` lulus (49 test, 6 tes live dilewati tanpa kredensial).
- Tes live dengan tiga akun nyata lulus: login, `/me`, produk kosong, dashboard, empat laporan, CRUD produk, penolakan sesi, kegagalan koneksi, dan pencabutan refresh token saat logout.
- UI live di Chrome diverifikasi untuk Beranda, Kasir, Produk, Keuangan, Lainnya, Profil, serta peran kasir dan finance.
- Database bisnis masih kosong: belum ada produk, bahan, akun kas, saldo awal, atau transaksi. Isi master data melalui aplikasi sebelum go-live.
- Koneksi backend dan startup hingga layar login telah diuji pada HP Android fisik melalui USB. Alur transaksi dan printer thermal pada perangkat fisik masih perlu diuji.

[Panduan pengguna](docs/GUIDE.md) · [Kontrak API](docs/API_CONTRACT.md) · [Pedoman UI](docs/UI_GUIDELINES.md) · [Handoff](docs/HANDOFF.md) · [Pengujian](docs/TESTING.md)
