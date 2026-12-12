# Changelog

## Backend production Render, 12 Desember 2026

- `AppConfig.live()` memilih backend Render HTTPS untuk build release dan tetap memakai backend lokal untuk debug.
- Timeout request remote 90 detik (lokal 20 detik), timeout koneksi 30 detik, dan health check memakai timeout yang sama untuk cold start Render Free.
- `run_live.ps1` mendapat opsi `-Production` untuk menjalankan debug terhadap Render tanpa USB atau ADB reverse.
- Semua endpoint tetap melalui `AppConfig.resource()` sehingga otomatis mengikuti `API_BASE_URL`.
- Checkout tetap menyimpan intent dan mengirim ulang `Idempotency-Key` yang sama; tidak ada retry otomatis untuk request mutasi.
- Verifikasi: health Render `status: ok` dan `database: ok`, endpoint tanpa auth mengembalikan 401, Supabase Auth terjangkau, 52 tes lulus, 6 tes live dilewati karena kredensial tidak tersedia.
- Release APK universal 55,1 MB dan split per ABI 17,7–21,5 MB; startup login production terverifikasi di emulator tanpa ADB reverse (`docs/ui-review/render-release-login.png`).

## Pembersihan file tidak terpakai, 11 Desember 2026

- Hapus dependensi `cupertino_icons` yang tidak dipakai dari `pubspec.yaml`; `pubspec.lock` diperbarui.
- Audit seluruh `lib/`: semua file Dart reachable dari `main.dart`, termasuk `http_client_io.dart` melalui conditional import.
- Audit aset: hanya font Inter dan Cormorant Garamond yang dipakai; tidak ada aset gambar runtime yatim.
- Bersihkan artefak build dan cache (~3.7 GB: `build/`, `.dart_tool/`, `ephemeral`, `.flutter-plugins-dependencies`) dengan `flutter clean`, lalu jalankan ulang `flutter pub get`.
- `flutter analyze` bersih dan `flutter test` 49 lulus sebelum artefak build dibersihkan.

## Ikon Android, 11 Desember 2026

- Terapkan set ikon dari `IconKitchen-Output` ke `android/app/src/main/res`.
- Ganti `ic_launcher.png` template Flutter pada mdpi–xxxhdpi.
- Tambahkan adaptive icon `mipmap-anydpi-v26/ic_launcher.xml` dengan layer background, foreground, dan monochrome.
- Verifikasi `flutter build apk --debug`, isi APK, pemasangan di emulator, dan ikon Tea Time muncul di app drawer (`docs/ui-review/android-launcher-icon.png`).

## Halaman daftar data, 11 Desember 2026

- Hapus seluruh tombol/ikon **Muat ulang**; daftar memakai pull-to-refresh (`RefreshIndicator` + `AlwaysScrollableScrollPhysics`).
- Empty state hanya menampilkan satu CTA utama di tengah dan menyembunyikan FAB (`TeaRefreshEmpty`).
- `TeaListFab` menjadi `FloatingActionButton` lingkaran standar dengan ikon `+` saja, tampil hanya saat data tersedia.
- Search bar dan tombol Filter digabung sejajar dalam `TeaSearchFilterBar`.
- Terapkan pola yang sama pada daftar Pembelian, Pengeluaran, Riwayat, Bahan, Anggota, Modal, Persediaan, Mutasi, Produksi, Produk, Pengguna, Resep, dan Buku Kas.
- Perbarui pengujian daftar 0, 20, 21 catatan dan akses hanya-baca; total 49 tes lulus.

## Form menu Lainnya, 11 Desember 2026

Hapus AppBar ganda pada form anggota, modal, pembelian dan produksi. Bidang input memakai label di atas kartu putih dengan radius dan padding 16 dp. Tombol utama setinggi 52 dp berada di area bawah. Pengaturan usaha, item pembelian, filter dan alasan pembatalan kini menggunakan halaman form.

## Splash screen, 11 Desember 2026

Pusatkan seluruh konten splash pada sumbu horizontal.

## Metode pembayaran, 11 Desember 2026

Perbarui kartu Tunai, QRIS, Transfer Bank dan ringkasan pembayaran. Input tunai memakai pemisah ribuan titik dan menyediakan nominal cepat. Konfirmasi nontunai direset ketika kasir mengganti metode.

## Backend lokal melalui USB, 11 Desember 2026

Tambahkan opsi `-Usb` pada launcher PowerShell untuk meneruskan port 3000 melalui ADB dan memilih alamat API debug yang sesuai.

## Dock navigasi, 11 Desember 2026

Dock putih mengambang untuk navigasi utama. Tombol Kasir emas (#E5A93B) berada di antara Produk dan Keuangan pada tampilan owner.

## 10 Desember 2026 — Startup tanpa flag

### Ditambahkan

- `AppConfig.live()` dengan konfigurasi publik default di `lib/config.dart`: `127.0.0.1:3000` untuk Chrome/desktop, `10.0.2.2:3000` untuk Android non-web, serta Supabase URL dan publishable key proyek.
- Tes `AppConfig.live()` untuk memastikan default tersedia dan override tetap menang.

### Diubah

- `flutter run` sekarang langsung berjalan tanpa `--dart-define-from-file`.
- `run_live.ps1` menjalankan `flutter run` biasa; `.vscode/launch.json` tidak lagi memaksa file env.
- Pesan konfigurasi startup menjelaskan default dan cara override.
- Dokumentasi runbook diperbarui: `flutter run` sebagai jalur utama, override hanya untuk staging/device/HTTPS.
- Total tes menjadi 39 (6 tes live dilewati tanpa kredensial).

## 10 Desember 2026 — Mock removal dan backend live

### Dihapus

- Development/Mock Mode dari runtime: `DEV_MOCK`, `AppConfig.useMock()`, `developmentPreview`, `demoSession`, `DevelopmentHome`, login demo, owner demo, banner data contoh, dan fallback data lokal.
- `lib/development.dart` (dipindahkan menjadi fixture `test/support/mock_api.dart`).
- `run_dev.ps1` dan dua konfigurasi VS Code mock.

### Diubah

- `lib/main.dart`: startup `Splash → validasi konfigurasi → Supabase init → health check /health → session gate`; error konfigurasi dan koneksi memiliki state yang jelas.
- `lib/session.dart`: hanya Supabase Auth; parameter demo dihapus.
- `.env.staging.json` hanya memuat `API_BASE_URL`, `SUPABASE_URL`, `SUPABASE_ANON_KEY`.
- `run_live.ps1` dan `.vscode/launch.json` hanya menjalankan backend asli (Chrome dan Android).
- Akun uji diprovisikan: owner@teatime.id, kasir@teatime.id, finance@teatime.id.
- Migration backend `001`–`006` diterapkan ke Supabase live.
- Verifier backend mendukung JWKS ES256/RS256/EdDSA dan HS256 legacy.

### Ditambahkan

- `test/live_backend_test.dart` opt-in: login tiga peran, `/me`, empty state, laporan, CRUD produk, error, logout/refresh revocation.
- Dokumentasi live-only di README, AGENTS, API_CONTRACT, HANDOFF, PROGRESS, TASKS, PROJECT_CONTEXT, GUIDE, UI_GUIDELINES, dan TESTING.
- Screenshot live Chrome `docs/ui-review/live-*.png` untuk login, Beranda, lima tab owner, profil, kasir, finance, logout, dan error state backend.

### Diperbaiki

- Token Supabase ES256 tidak lagi ditolak backend saat `SUPABASE_JWT_SECRET` legacy juga diisi.
- Startup tidak lagi membuka sesi demo ketika konfigurasi live tidak tersedia.

## 10 Desember 2026 — Startup debug

Debug tanpa define layanan membuka login mock. Ditambahkan launcher PowerShell dan VS Code untuk mock dan live, entry point web, transport REST untuk Chrome, serta akses owner demo ke formulir operasional. Perilaku ini dihapus pada milestone live-only di atas.

## Integrasi backend lokal, 9 Desember 2026

Penyelarasan izin backend, pengaturan checkout, kontrak operasi, nota, HPP dan laporan. Halaman Pengguna menautkan akun Supabase terverifikasi melalui endpoint owner. Pengaturan mendukung PATCH dengan revision dan ekspor mendukung CSV server.


## 9 Desember 2026 — Redesign lima board final

### Ditambahkan

- Design system baru `lib/ui/tea_design.dart` (token, tema, kartu, pil status, menu, empty/error/loading, pemilih periode, pencarian).
- Status bar halaman profil, pengaturan, pengguna, ekspor, bantuan, tentang.
- Halaman Notifikasi dan Laporan Penjualan (analitik) dengan grafik batang.
- Kalkulator HPP mandiri (`HppCalculator`) yang memilih produk otomatis.
- Buku Kas, Modal, Pengeluaran, Pembelian dari tab Keuangan.
- Aksi Bagikan/Cetak pada nota melalui clipboard.
- `test/redesign_test.dart` untuk alur beranda, checkout QRIS, KTM, tambah produk, dan single-appbar.
- `tools/ui_review.py` untuk verifikasi visual emulator.

### Diubah

- Tema Material 3: warna, tipografi, appbar, navigation bar, tombol, input, kartu, chip, snackbar.
- Login: label eksplisit, "Ingat saya" persisten, tombol cokelat, tautan bantuan.
- Beranda: kartu pendapatan, metrik laba/pengeluaran, CTA transaksi, akses cepat kontekstual.
- Kasir: kartu produk, stepper, chip kategori, ringkasan keranjang.
- Keranjang: tombol KTM, rincian diskon, total, CTA lanjutan.
- Checkout: ringkasan item, toggle KTM, halaman metode pembayaran penuh, layar sukses baru.
- Nota: badge status/KTM, format tanggal Indonesia, rincian item.
- Produk: daftar kartu dengan SKU/stok, form berlabel, detail terstruktur.
- Resep: kartu komposisi, badge status, aksi hitung/setujui HPP.
- Keuangan: ringkasan kas, menu laporan dan operasional, modal, buku kas.
- Lainnya: grup menu Akun/Operasional/Bantuan.
- `records.dart`: kartu baris, badge status, subtitle kontekstual, paginasi.
- API demo diperluas dengan data sintetis semua modul.
- `.gitignore` mengabaikan `.commandcode/`.

### Diperbaiki

- Overflow 200% text scale pada kasir, keranjang, dan dashboard.
- Assertion `ListTile` di dalam kartu (sekarang `TeaCard` berbasis `Material`).
- Double appbar pada halaman yang sudah memiliki `Scaffold`.
- Email panjang pada profil dipindah ke bawah nama.
- Baris diskon KTM tidak lagi tampil saat diskon belum diaktifkan.

## Sebelumnya

Riwayat fitur lengkap ada pada 30 commit sebelumnya (`git log --oneline`): fondasi auth, REST, katalog, keranjang, checkout idempotent, nota/void, produk/bahan/resep/HPP, laporan, pengeluaran, pembelian, produksi, inventaris, modal, buku kas, dan pengaturan.
