# Progres proyek

## Backend production Render, 12 Desember 2026

Build release kini memakai `https://tea-time-pos-api.onrender.com/api/v1`; debug tetap memakai backend lokal. Health Render mengembalikan `status: ok` dan `database: ok`. Timeout remote 90 detik dan koneksi 30 detik menyerap cold start; request mutasi tidak di-retry otomatis, dan checkout mengirim ulang intent dengan `Idempotency-Key` yang sama. `flutter analyze` bersih dan 52 tes lulus (6 tes live dilewati karena kredensial tidak tersedia). APK release dipasang di emulator tanpa ADB reverse dan mencapai layar login production (`docs/ui-review/render-release-login.png`).

## Pembersihan file tidak terpakai, 11 Desember 2026

Dependensi `cupertino_icons` dihapus karena tidak dipakai. Audit import graph dari `lib/main.dart` menunjukkan semua file Dart reachable, termasuk `http_client_io.dart` lewat conditional import. Tidak ada aset runtime yatim. Artefak build dan cache dibersihkan dengan `flutter clean` (~3.7 GB) dan `flutter pub get` dijalankan ulang. `flutter analyze` bersih dan 49 tes lulus sebelum artefak dibersihkan.

## Ikon Android, 11 Desember 2026

Ikon launcher Android memakai aset logo Tea Time dari IconKitchen. Semua kepadatan mipmap diganti dan adaptive icon API 26+ ditambahkan (background, foreground, monochrome). APK debug berhasil dibangun dan dipasang di emulator; logo Tea Time tampil di app drawer menggantikan ikon template Flutter.

## Halaman daftar data, 11 Desember 2026

Seluruh halaman daftar diseragamkan: pull-to-refresh (`RefreshIndicator` + `AlwaysScrollableScrollPhysics`) menggantikan semua tombol/ikon **Muat ulang**, empty state hanya menampilkan satu CTA di tengah dan menyembunyikan FAB, FAB memakai bentuk lingkaran dengan ikon `+` hanya saat data tersedia, serta Search dan Filter berada dalam satu baris. Pratinjau widget `list-standard-filled.png` dan `list-standard-empty.png` tersimpan di `docs/ui-review/`. `flutter analyze` bersih dan `flutter test` lulus 49 pengujian (6 tes live dilewati).

## Form menu Lainnya, 11 Desember 2026

Form operasional, pengaturan usaha dan ekspor di menu Lainnya memakai kartu input dengan label tetap dan tombol utama di bawah. Uji navigasi mencakup Tambah Anggota, Setoran Modal, Draf Pembelian dan Draf Produksi.

## Splash screen, 11 Desember 2026

Splash diverifikasi pada emulator Android dengan backend live. Uji potret dan lanskap mengukur posisi horizontal kelima elemen. Analisis bersih, 41 tes lulus dan 6 tes live dilewati.

## Metode pembayaran, 11 Desember 2026

Halaman Metode Pembayaran menampilkan kartu metode yang diaktifkan backend, input rupiah bertitik, lima chip nominal, banner kembalian, dan ringkasan pembayaran.

## Backend lokal melalui USB, 11 Desember 2026

HP fisik ALI-NX1 berhasil membaca health check API dan database melalui USB. APK debug terpasang dan mencapai layar login.

## Dock navigasi, 11 Desember 2026

Dock navigasi owner diterapkan. Pemeriksaan statis bersih dan 39 pengujian lulus. Enam pengujian live dilewati karena kredensial tidak tersedia di environment pengujian.

## Startup tanpa flag, 10 Desember 2026

**Selesai.** `flutter run` berjalan tanpa parameter konfigurasi.

- `AppConfig.live()` mengisi define kosong dengan konfigurasi publik default di `lib/config.dart`.
- Default Chrome/desktop `127.0.0.1:3000`; default Android non-web `10.0.2.2:3000`; Supabase URL dan publishable key proyek.
- `--dart-define` dan `--dart-define-from-file` tetap tersedia untuk override staging/perangkat fisik/HTTPS.
- `run_live.ps1` dan `.vscode/launch.json` tidak lagi memaksa `.env.staging.json`.
- Pesan konfigurasi dan tes startup diperbarui; ditambahkan tes `AppConfig.live()`.
- `flutter analyze` bersih dan `flutter test` lulus 39 test (6 tes live dilewati tanpa kredensial).

## Mock removal dan integrasi backend live, 10 Desember 2026

**Selesai.** Runtime frontend sekarang sepenuhnya live.

- Development/Mock Mode dihapus dari `lib/`: `useMock`, `developmentPreview`, `demoSession`, `DevelopmentHome`, login demo, owner demo, banner data contoh, dan fallback lokal.
- `lib/development.dart` dihapus; fixture pindah ke `test/support/mock_api.dart`.
- Startup baru: Splash → validasi konfigurasi → Supabase init → health check `GET /health` → session check → Login/Dashboard. Konfigurasi tidak valid menampilkan instruksi; backend gagal menampilkan tombol **Coba lagi**.
- `.env.staging.json`, `run_live.ps1`, dan `.vscode/launch.json` memakai konfigurasi live. `run_dev.ps1` dihapus.
- Tiga akun Supabase Auth diprovisikan: `owner@teatime.id` (OWNER), `kasir@teatime.id` (CASHIER), `finance@teatime.id` (FINANCE).
- Migration backend `001`–`006` diterapkan ke Supabase live. Verifier backend diperbaiki agar mendukung token ES256 melalui JWKS sekaligus HS256 legacy.

**Pengujian**

- `flutter analyze`: bersih.
- `flutter test`: 39 lulus; 6 tes live dilewati tanpa kredensial.
- Live test tiga peran: login Supabase, `/me`, empty state, dashboard, empat laporan, CRUD produk, token invalid, kegagalan koneksi, logout/refresh revocation.
- Chrome live: owner (Beranda, Kasir, Produk, Keuangan, Lainnya, Profil, logout), kasir (Kasir/Riwayat/Profil), finance (Beranda/Riwayat/Keuangan/Profil). Screenshot `docs/ui-review/live-*.png`.

**Data live**

- 0 produk, 0 bahan, 0 akun kas, 0 penjualan. Empty state tampil benar.
- Checkout live belum dijalankan agar tidak meninggalkan transaksi uji; jalur checkout diuji pada Express + PGlite terisolasi.

**Terbuka**

- Remote Git frontend belum tersedia.
- Master data, akun kas, opening stock/cash, dan kebijakan refund/KTM menunggu owner.
- Android fisik dan printer belum diuji.

## Integrasi backend lokal, 9 Desember 2026

Flutter terhubung ke router Express lokal melalui bearer JWT. Pengujian lintas repo memeriksa tiga peran, pembacaan modul, penolakan akses, refresh dan replay checkout.

## Redesign lima board final, 9 Desember 2026

- Design system baru di `lib/ui/tea_design.dart` menggantikan token lama.
- Lima tab (`Beranda`, `Kasir`, `Produk`, `Keuangan`, `Lainnya`) dirombak sesuai board.
- Sub-layar: notifikasi, analitik, keranjang, checkout, metode pembayaran, sukses, nota, detail produk, resep, HPP, buku kas, laba rugi, arus kas, modal, profil, pengaturan, pengguna, ekspor, bantuan, tentang.
- Daftar/form generik (`records.dart`) diberi kartu, badge status, subtitle kontekstual, pencarian, dan paginasi konsisten.
- Tooling review `tools/ui_review.py`.
- `flutter analyze` bersih dan `flutter test` lulus saat itu (36 test).

## Sebelumnya

30+ commit berisi fondasi fungsional: auth/session, REST client, katalog, keranjang, checkout idempotent, nota & void, produk, bahan, resep & HPP, laporan, pengeluaran, pembelian, produksi, inventaris, modal & buku kas, pengaturan, serta pengujian per modul. Detail per commit ada di `git log`.

## Status dokumentasi

- `README.md`, `AGENTS.md`, `docs/API_CONTRACT.md`, `docs/HANDOFF.md`, `docs/PROGRESS.md`, `docs/TASKS.md`, `docs/CHANGELOG.md`, `docs/PROJECT_CONTEXT.md`, `docs/GUIDE.md`, `docs/UI_GUIDELINES.md`, dan `docs/TESTING.md` diperbarui pada milestone live-only.
- Repository frontend belum memiliki remote Git.
