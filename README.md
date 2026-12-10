# Tea Time POS Mobile

Aplikasi kasir internal berbasis Flutter untuk Android dan web. Kasir memilih produk, meninjau keranjang, dan mengonfirmasi pembayaran. Owner mengelola katalog, bahan, resep, HPP, persediaan, dan keuangan sesuai izin profil. Seluruh data bisnis berasal dari REST API `tea-time-pos-api`; tidak ada data demo di runtime.

Tampilan mengikuti lima board final di `docs/design-references/`. Screenshot verifikasi live ada di `docs/ui-review/`.

## Prasyarat

1. Backend Express berjalan di `http://127.0.0.1:3000` dengan database Supabase yang sudah dimigrasikan.
2. Endpoint `GET /api/v1/health` mengembalikan `status: ok` dan `database: ok`.
3. Akun Supabase Auth aktif dengan profil di tabel `profiles`.
4. File lokal `.env.staging.json` berisi:

```json
{
  "API_BASE_URL": "http://127.0.0.1:3000/api/v1",
  "SUPABASE_URL": "https://PROJECT_REF.supabase.co",
  "SUPABASE_ANON_KEY": "PUBLIC_KEY"
}
```

Jangan pernah menaruh service-role key, JWT secret, atau password database di repo frontend.

## Menjalankan aplikasi

### Chrome

```powershell
flutter pub get
flutter run -d chrome --dart-define-from-file=.env.staging.json
```

Atau lewat launcher yang tersedia:

```powershell
.\run_live.ps1 -Device chrome
```

Konfigurasi Run and Debug VS Code **Tea Time — Chrome (Live API)** menjalankan perintah yang sama.

### Android Emulator

Emulator tidak dapat menjangkau `127.0.0.1` host. Gunakan `10.0.2.2`:

```powershell
# .env.android.json
# { "API_BASE_URL": "http://10.0.2.2:3000/api/v1", ... }
flutter run -d <emulator-id> --dart-define-from-file=.env.android.json
```

Lihat ID perangkat dengan `flutter devices`. Konfigurasi VS Code **Tea Time — Android (Live API)** memakai perangkat Android yang dipilih di status bar.

### Perangkat Android Fisik

Gunakan alamat LAN host (mis. `http://192.168.1.10:3000/api/v1`) atau backend HTTPS. Pastikan ponsel dan komputer berada di jaringan yang sama serta firewall mengizinkan port 3000. Build release memerlukan HTTPS.

```powershell
flutter run -d <device-id> --dart-define-from-file=.env.device.json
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

- `flutter analyze` bersih dan `flutter test` lulus (38 test, 6 tes live dilewati tanpa kredensial).
- Tes live dengan tiga akun nyata lulus: login, `/me`, produk kosong, dashboard, empat laporan, CRUD produk, penolakan sesi, kegagalan koneksi, dan pencabutan refresh token saat logout.
- UI live di Chrome diverifikasi untuk Beranda, Kasir, Produk, Keuangan, Lainnya, Profil, serta peran kasir dan finance.
- Database bisnis masih kosong: belum ada produk, bahan, akun kas, saldo awal, atau transaksi. Isi master data melalui aplikasi sebelum go-live.
- Perangkat Android fisik, printer thermal, dan remote Git frontend belum tersedia.

[Panduan pengguna](docs/GUIDE.md) · [Kontrak API](docs/API_CONTRACT.md) · [Pedoman UI](docs/UI_GUIDELINES.md) · [Handoff](docs/HANDOFF.md) · [Pengujian](docs/TESTING.md)
