# AGENTS.md — Tea Time POS Mobile

Panduan kerja untuk AI agent atau developer yang melanjutkan repository ini.

## Status proyek

- Frontend redesign lima board final di `docs/design-references/` tetap dipertahankan.
- Runtime **live-only**: seluruh data bisnis berasal dari REST API Express dan Supabase Auth. Tidak ada Development/Mock Mode, data demo, owner demo, atau fallback lokal di `lib/`.
- Startup: Splash → validasi konfigurasi → inisialisasi Supabase → health check backend → session check → Login/Dashboard.
- `flutter analyze` bersih dan `flutter test` lulus 52 pengujian; 6 tes live dilewati bila kredensial tidak diberikan. `flutter run` langsung memakai default live.
- Backend production: `https://tea-time-pos-api.onrender.com/api/v1` (health `status: ok`, `database: ok`). Build release memakai URL ini; debug memakai backend lokal.
- Verifikasi live Chrome: login tiga peran, dashboard real user, empty state, navigasi lima tab, profil, logout, CRUD produk, laporan, dan pemetaan error.
- Database bisnis live masih kosong (produk, bahan, kas, saldo awal, transaksi). Empty state adalah perilaku yang benar.
- Repository frontend memiliki remote `https://github.com/chriswnt/tea-time-pos-mobile.git`. Jangan menambahkan co-author AI pada commit.

## Stack dan batas arsitektur

- Flutter/Dart untuk Android dan web. Jangan membuat project baru atau mengganti stack.
- `Provider` menyimpan state keranjang. Repository/service layer dan REST client dipertahankan.
- Supabase Auth menangani sesi. Data bisnis melalui REST API backend terpisah (`tea-time-pos-api`).
- Frontend tidak boleh mengakses tabel Supabase langsung. Backend adalah otoritas stok, HPP, kas, laporan, izin, dan audit.
- Konfigurasi live memakai nilai publik default di `lib/config.dart`: release ke Render, debug ke backend lokal. `--dart-define` atau `--dart-define-from-file=.env.staging.json` hanya untuk menimpa. Jangan commit kredensial server, service-role key, JWT secret, atau password database.
- Fixture mock hanya boleh berada di `test/support/` dan tidak boleh diimpor oleh `lib/`.

## Perintah penting

```sh
flutter pub get
flutter analyze
flutter test
flutter run
flutter run -d chrome
.\run_live.ps1 -Device chrome
.\run_live.ps1 -Production -Device chrome
flutter build web --debug
flutter build apk --release
flutter build apk --release --split-per-abi
```

Debug memakai default lokal: `127.0.0.1:3000` untuk Chrome/desktop dan `10.0.2.2:3000` untuk Android non-web. `-Production` menimpa ke Render. Build release otomatis memakai Render HTTPS. Request remote memakai timeout 90 detik (koneksi 30 detik) untuk cold start; jangan menambahkan retry otomatis untuk mutasi, dan pertahankan idempotency key checkout.

Tes live opt-in:

```powershell
$env:API_BASE_URL='https://tea-time-pos-api.onrender.com/api/v1'
$env:TEATIME_OWNER_EMAIL='owner@teatime.id'
$env:TEATIME_OWNER_PASSWORD='<rahasia>'
flutter test test/live_backend_test.dart
```

## Visual review

```sh
adb devices
flutter build apk --debug --dart-define-from-file=.env.android.json
adb -s emulator-5580 install -r build/app/outputs/flutter-apk/app-debug.apk
python tools/ui_review.py "tap=Masuk" cap=02-beranda
python tools/ui_review.py list
python tools/ui_review.py back down "tap=Produk"
```

Gunakan `ADB_SERIAL` bila emulator bukan `emulator-5580`. Jangan mengklaim verifikasi visual tanpa screenshot aktual.

## Peta file

- `lib/main.dart` — bootstrap, validasi konfigurasi, Supabase init, health check, retry, session gate.
- `lib/config.dart` — validasi `API_BASE_URL`, `SUPABASE_URL`, `SUPABASE_ANON_KEY`; default release Render, default debug lokal, timeout cold start.
- `lib/session.dart` — login Supabase, profil, logout.
- `lib/session_store.dart` — persistensi sesi di secure storage.
- `lib/api.dart` — REST client, envelope `data`, error, refresh token, idempotency.
- `lib/backend_api.dart` — pemetaan kontrak Express `/api/v1`.
- `lib/staff.dart` — role dan permission helper.
- `lib/workspace.dart` — bottom navigation lima tab dan lazy tab state.
- `lib/dashboard.dart` — Beranda, notifikasi, analitik.
- `lib/pos.dart` — katalog, keranjang, KTM.
- `lib/checkout.dart` — checkout, metode pembayaran, sukses, retry idempotent.
- `lib/sales.dart` — nota, bagikan/cetak, void.
- `lib/products.dart`, `lib/product_detail.dart`, `lib/costing.dart` — produk, detail, resep, HPP.
- `lib/finance.dart`, `lib/financial_report.dart` — keuangan, buku kas, modal, laporan.
- `lib/more.dart` — Lainnya, profil, pengaturan, pengguna, ekspor, bantuan.
- `lib/records.dart` — daftar/form generik untuk modul operasional.
- `lib/reports.dart` — laporan penjualan dan grafik.
- `lib/ui/tea_design.dart` — token warna, tema, komponen bersama.
- `test/support/mock_api.dart` — fixture MockApi/MockHome khusus pengujian. Bukan runtime.
- `docs/design-references/` — lima board final yang mengikat arah visual.
- `docs/ui-review/` — screenshot verifikasi, termasuk seri `live-*.png`.
- `../teatime_api_be/` — backend Express. Folder `../latihan_webservice_be/` bukan backend Tea Time.

## Aturan wajib

1. Jangan mengubah technology stack, struktur repository backend, atau memisahkan frontend/backend.
2. Jangan membuat desain alternatif. Semua halaman harus mengacu lima board final.
3. Jangan menambahkan kembali mock mode, data demo runtime, atau fallback lokal. Jika API gagal, tampilkan error/empty state.
4. Pertahankan Provider, REST API, Supabase Auth, permission check, dan aturan runtime live-only.
5. Pertahankan perilaku idempotent checkout dan penyimpanan intent di secure storage.
6. Setiap perubahan wajib melewati `flutter analyze` dan `flutter test`.
7. Setelah perubahan visual, jalankan aplikasi live, ambil screenshot, bandingkan dengan board, dan simpan di `docs/ui-review/`.
8. Jangan mengklaim verifikasi visual tanpa screenshot aktual.
9. Jangan meng-commit kredensial, `.env.*`, `key.properties`, atau file signing.
10. Jangan membuat empty commit atau memanipulasi Git history.
11. Perbarui `docs/PROGRESS.md`, `docs/TASKS.md`, `docs/HANDOFF.md`, dan `docs/CHANGELOG.md` setelah milestone.

## Batasan yang masih terbuka

- Database live belum memiliki produk, bahan, akun kas, saldo awal, atau transaksi.
- Kebijakan opening stock, opening cash, KTM, refund, dan go-live harus disetujui owner.
- Perangkat Android fisik dan printer thermal belum diuji.
- Ekspor file dan cetak langsung masih terbatas (CSV/JSON ke clipboard; nota disalin sebagai teks).
- Remote Git frontend sudah tersedia di `chriswnt/tea-time-pos-mobile`.
- Uji live E2E dengan kredensial owner/kasir/finance belum dijalankan pada sesi production Render karena kata sandi tidak tersedia.
- Backend live memerlukan JWKS/HS256 verifier yang sudah diperbaiki; migration sudah diterapkan ke Supabase.

## Tugas berikutnya

Lihat `docs/TASKS.md` bagian **Exact next task**. Prioritaskan pengisian master data dan konfigurasi kas, lalu verifikasi Android, sebelum menambah fitur visual baru.
