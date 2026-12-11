# Changelog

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
