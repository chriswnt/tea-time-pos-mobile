# Handoff — Live Backend Integration

## Startup tanpa flag, 10 Desember 2026

`flutter run` sekarang langsung memakai backend live tanpa `--dart-define-from-file`. `AppConfig.live()` mengisi define yang kosong dengan konfigurasi publik default di `lib/config.dart`:

- Chrome/desktop: `http://127.0.0.1:3000/api/v1`.
- Android non-web: `http://10.0.2.2:3000/api/v1` dipilih otomatis.
- `SUPABASE_URL` dan publishable key proyek Tea Time.

Override `--dart-define` / `--dart-define-from-file` tetap didukung untuk staging, perangkat fisik, atau backend HTTPS. `run_live.ps1` dan `.vscode/launch.json` tidak lagi memaksa file env. Konfigurasi yang ditimpa secara tidak valid tetap menampilkan pesan konfigurasi; backend yang tidak tersedia menampilkan **Coba lagi**.

## Live-only runtime, 10 Desember 2026

Frontend sekarang hanya memakai Supabase Auth dan REST API Express. Development/Mock Mode, `AppConfig.useMock()`, `developmentPreview`, `demoSession`, `DevelopmentHome`, login demo, owner demo, banner development, dan fallback data lokal sudah dihapus dari `lib/`. Fixture sintetis dipindahkan ke `test/support/mock_api.dart` dan hanya diimpor oleh pengujian.

### Perubahan utama

- `lib/config.dart`: `useMock` dihapus. `AppConfig.live()` menambahkan default publik; `AppConfig.read()` memvalidasi URL dan kunci. HTTP lokal hanya diizinkan pada debug.
- `lib/main.dart`: startup baru `Splash → validasi konfigurasi → Supabase init → health check GET /health → session gate`. Konfigurasi tidak valid menampilkan pesan; backend gagal menampilkan **Coba lagi**.
- `lib/session.dart`: login hanya melalui Supabase Auth. Parameter `onDemo`, autofill demo, dan teks bantuan demo dihapus.
- `lib/development.dart` dihapus. `MockApi`/`MockHome` hanya ada di test.
- `.env.staging.json` tidak lagi memuat `DEV_MOCK` dan bersifat opsional.
- `run_dev.ps1` dihapus; `run_live.ps1` menjalankan `flutter run` dan meneruskan `-d` bila diberikan.
- `.vscode/launch.json` hanya memiliki konfigurasi live untuk Chrome dan Android, tanpa `toolArgs`.

### Akun uji yang diprovisikan

| Peran | Email | Profil |
|---|---|---|
| OWNER | `owner@teatime.id` | Owner Tea Time |
| CASHIER | `kasir@teatime.id` | Kasir Tea Time |
| FINANCE | `finance@teatime.id` | Finance Tea Time |

Kata sandi dibagikan melalui kanal privat dan tidak ditulis di repository. Akun dibuat di Supabase Auth dengan email terkonfirmasi dan baris `profiles` aktif.

### Backend live

- Migration `001`–`006` diterapkan ke Supabase proyek `qgyvcxjckissmoyyqola`.
- `src/auth/verifier.js` diperbaiki agar memilih JWKS untuk token ES256/RS256/EdDSA dan tetap menerima HS256 legacy. Sebelum perbaikan, semua token Supabase ES256 ditolak `401 UNAUTHENTICATED`.
- Backend Express berjalan di `http://127.0.0.1:3000`; `GET /api/v1/health` mengembalikan `status: ok`, `database: ok`.
- Database bisnis masih kosong: 0 produk, 0 bahan, 0 akun kas, 0 penjualan. Empty state adalah perilaku yang benar sampai owner mengisi master data.

### Verifikasi

- `flutter analyze`: bersih.
- `flutter test`: 39 lulus, 6 tes live dilewati tanpa kredensial.
- `test/live_backend_test.dart` dengan tiga akun nyata: login owner/kasir/finance, `/me`, empty state, dashboard, empat laporan, CRUD produk + cleanup, token tidak valid, kegagalan koneksi, dan logout yang mencabut refresh token.
- `test/backend_integration_test.dart`: checkout idempotent, resep/HPP, pembelian, pengeluaran, dan laporan pada router Express + PGlite terisolasi.
- Chrome live (build web debug tanpa define): login owner, Beranda kosong, lima tab owner, profil, logout, login kasir (Kasir/Riwayat/Profil), login finance (Beranda/Riwayat/Keuangan/Profil), dan session restore setelah reload halaman. `flutter build web --debug` tanpa flag juga diverifikasi menampilkan login dan berhasil masuk owner.
- Screenshot tersimpan di `docs/ui-review/live-startup-default.png`, `live-dashboard-default.png`, `live-login.png`, `live-dashboard-empty.png`, `live-tab-kasir.png`, `live-tab-produk.png`, `live-tab-keuangan.png`, `live-tab-lainnya.png`, `live-profile.png`, `live-cashier.png`, `live-finance.png`, `live-logout.png`, `live-session-restored.png`, dan `live-error-state.png`.

### Blocker dan risiko

- Repository frontend belum memiliki remote Git; push belum mungkin. Backend memiliki remote GitHub.
- Belum ada akun kas, saldo awal kas, opening stock, produk, atau bahan. Checkout live belum dijalankan agar tidak meninggalkan transaksi uji pada database owner; jalur checkout diuji pada database PGlite terisolasi.
- Perangkat Android fisik dan printer thermal belum diuji.
- Kebijakan KTM, refund, opening balance, dan go-live masih menunggu persetujuan owner.
- Ekspor file dan cetak langsung masih terbatas pada clipboard.

## Exact next task

1. Isi master data melalui UI owner: produk, bahan, resep/HPP, akun kas, dan saldo awal yang disetujui owner.
2. Setelah akun kas tersedia, lakukan satu checkout uji terkontrol di staging dan void dengan alasan yang jelas; verifikasi buku kas dan laporan.
3. Verifikasi Android Emulator dengan `API_BASE_URL=http://10.0.2.2:3000/api/v1`, lalu perangkat fisik dengan IP LAN/HTTPS.
4. Sediakan remote Git frontend dan push milestone.

## Riwayat redesign (9 Desember 2026)

Redesign berdasarkan lima board final sudah selesai dan tidak boleh diubah arah visualnya: design system `lib/ui/tea_design.dart`, Beranda/notifikasi/analitik, Kasir/keranjang/checkout/metode bayar/sukses/nota, Produk/resep/HPP, Keuangan/buku kas/modal/laporan, Lainnya/profil/pengaturan/pengguna/ekspor, serta records generik. Screenshot lama tetap menjadi referensi historis; screenshot `live-*` adalah bukti runtime terbaru.

## Catatan Git

- Branch `main`.
- Frontend belum memiliki remote; `git remote -v` kosong.
- Backend memiliki remote `https://github.com/chriswnt/tea-time-pos-api.git`.
- Jangan membuat empty commit atau memanipulasi history.

Terakhir diperbarui: 10 Desember 2026.
