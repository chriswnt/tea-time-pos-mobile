# Handoff — Live Backend Integration

## Backend production Render, 12 Desember 2026

- Release default: `https://tea-time-pos-api.onrender.com/api/v1`; health `status: ok`, `database: ok`.
- Debug default tetap lokal: Chrome/desktop `127.0.0.1:3000`, Android Emulator `10.0.2.2:3000`.
- Debug terhadap production tanpa USB/ADB reverse: `.\run_live.ps1 -Production -Device <device>`.
- Timeout remote 90 detik dan koneksi 30 detik untuk cold start Render Free; health check memakai timeout yang sama.
- Tidak ada retry otomatis untuk request mutasi. Checkout menyimpan intent dan mengirim ulang `Idempotency-Key` yang sama; `recovery_test` memverifikasi replay dengan kunci yang sama.
- Verifikasi: 52 tes lulus, 6 tes live dilewati karena kredensial tidak tersedia; health/database Render, endpoint tanpa auth 401, Supabase Auth terjangkau.
- APK release: `build/app/outputs/flutter-apk/app-release.apk` (55,1 MB); split arm64 20,1 MB, armeabi-v7a 17,7 MB, x86_64 21,5 MB. APK memakai debug signing dan siap di-install untuk pengujian; Play Store memerlukan keystore release.
- Bukti startup production di emulator tanpa ADB reverse: [render-release-login.png](ui-review/render-release-login.png). Login dengan akun nyata belum dijalankan karena kata sandi tidak tersedia.

## Pembersihan file tidak terpakai, 11 Desember 2026

Tidak ada file Dart yatim: seluruh `lib/` reachable dari `main.dart`, termasuk `http_client_io.dart` melalui conditional import. `cupertino_icons` dihapus dari `pubspec.yaml`. Aset runtime hanya font Inter dan Cormorant Garamond; file OFL tetap disimpan untuk lisensi. `build/` dan `.dart_tool/` sudah dibersihkan, jadi jalankan `flutter build apk` untuk membuat APK baru. `android/.gradle` (~19 MB) sengaja dipertahankan sebagai cache build. Dokumentasi dan screenshot di `docs/` tidak dihapus karena menjadi referensi visual dan bukti verifikasi.

## Ikon Android, 11 Desember 2026

Aset berasal dari `C:\Users\CHRISTIAN\Downloads\IconKitchen-Output\android\res` dan disalin ke `android/app/src/main/res`. Manifest sudah menunjuk `@mipmap/ic_launcher`; API 26+ memakai `mipmap-anydpi-v26/ic_launcher.xml` dengan layer background, foreground, dan monochrome, sedangkan perangkat lama memakai PNG per kepadatan. Screenshot app drawer: [android-launcher-icon.png](ui-review/android-launcher-icon.png). `play_store_512.png` dari folder sumber tidak dibundel ke aplikasi; salin terpisah saat menyiapkan listing Play Store. Untuk mengganti ikon lagi, timpa seluruh folder mipmap tersebut lalu jalankan `flutter build apk --debug`.

## Halaman daftar data, 11 Desember 2026

Semua daftar memakai `RefreshIndicator` dengan `AlwaysScrollableScrollPhysics`; tombol/ikon **Muat ulang** sudah dihapus. Empty state memakai `TeaRefreshEmpty` dengan satu CTA utama, dan FAB (`TeaListFab`) berbentuk `CircleBorder` berikon `+` hanya tampil saat data tersedia. `TeaSearchFilterBar` menempatkan Search dan tombol Filter dalam satu baris. Records memakai readPage untuk membedakan satu halaman penuh dari daftar dengan halaman lanjutan. Pratinjau widget terbaru: [daftar terisi](ui-review/list-standard-filled.png) dan [empty state](ui-review/list-standard-empty.png) pada 390×844. Pratinjau lama [Pembelian](ui-review/list-pembelian-widget.png) dan [Pengeluaran](ui-review/list-pengeluaran-widget.png) tetap menjadi referensi historis. Emulator live mencapai login.

## Form menu Lainnya, 11 Desember 2026

Komponen form bersama berada di `lib/ui/tea_form.dart`. Form yang dibuka melalui `openTeaBuilder` dan sudah menyediakan AppBar mengimplementasikan `TeaRoutePage`. Lihat pratinjau widget [Tambah Anggota](ui-review/more-member-widget.png) dan [Draf Produksi](ui-review/more-production-widget.png). Emulator live mencapai login. Verifikasi form live memerlukan sesi owner.

## Splash screen, 11 Desember 2026

Lihat [screenshot splash Android](ui-review/live-splash-centered.png) dan uji posisi elemen di `test/startup_test.dart`.

## Metode pembayaran, 11 Desember 2026

Pratinjau [pembayaran tunai](ui-review/payment-cash-widget.png) berasal dari widget test. APK debug live telah dijalankan sampai layar login di emulator. Halaman pembayaran dengan sesi kasir live belum diverifikasi.

## Backend lokal melalui USB, 11 Desember 2026

Untuk menghubungkan ulang HP debug ke backend lokal, jalankan `.\run_live.ps1 -Usb -Device <device-id>`. Skrip mengatur adb reverse untuk port 3000. Login dan transaksi pada perangkat fisik belum diuji.

## Dock navigasi, 11 Desember 2026

Workspace menyusun tujuan sesuai izin staf. Tampilan dock berada di `lib/ui/workspace_dock.dart`. Saat Kasir tersedia, posisi lekukan mengikuti tombolnya. Pratinjau dari widget test tersedia di [dock-owner-widget.png](ui-review/dock-owner-widget.png). APK debug live mencapai layar login di emulator. Verifikasi dock dengan sesi owner masih tertunda.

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

- Kata sandi akun uji tidak tersedia, sehingga live E2E terautentikasi belum dijalankan pada production Render.
- Belum ada akun kas, saldo awal kas, opening stock, produk, atau bahan. Checkout live belum dijalankan agar tidak meninggalkan transaksi uji pada database owner; jalur checkout diuji pada database PGlite terisolasi.
- Perangkat Android fisik dan printer thermal belum diuji.
- Kebijakan KTM, refund, opening balance, dan go-live masih menunggu persetujuan owner.
- Ekspor file dan cetak langsung masih terbatas pada clipboard.

## Exact next task

1. Jalankan live E2E dengan kredensial owner/kasir/finance terhadap `https://tea-time-pos-api.onrender.com/api/v1`.
2. Isi master data melalui UI owner: produk, bahan, resep/HPP, akun kas, dan saldo awal yang disetujui owner.
3. Setelah akun kas tersedia, lakukan satu checkout uji terkontrol di production dan void dengan alasan yang jelas; verifikasi buku kas dan laporan.
4. Verifikasi perangkat Android fisik dengan APK release production.

## Riwayat redesign (9 Desember 2026)

Redesign berdasarkan lima board final sudah selesai dan tidak boleh diubah arah visualnya: design system `lib/ui/tea_design.dart`, Beranda/notifikasi/analitik, Kasir/keranjang/checkout/metode bayar/sukses/nota, Produk/resep/HPP, Keuangan/buku kas/modal/laporan, Lainnya/profil/pengaturan/pengguna/ekspor, serta records generik. Screenshot lama tetap menjadi referensi historis; screenshot `live-*` adalah bukti runtime terbaru.

## Catatan Git

- Branch `main`, tracking `origin/main`.
- Frontend remote: `https://github.com/chriswnt/tea-time-pos-mobile.git`.
- Backend remote: `https://github.com/chriswnt/tea-time-pos-api.git`.
- Jangan membuat empty commit, menambahkan co-author AI, atau memanipulasi history.

Terakhir diperbarui: 12 Desember 2026.
