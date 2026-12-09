# AGENTS.md — Tea Time POS Mobile

Panduan kerja untuk AI agent atau developer yang melanjutkan repository ini.

## Status proyek

- Frontend redesign berdasarkan lima board final di `docs/design-references/` sudah diimplementasikan.
- Halaman utama: Login, Beranda, Kasir, Keranjang, Checkout, Metode Pembayaran, Pembayaran Sukses, Nota, Produk, Detail Produk, Resep, Hitung HPP, Keuangan, Buku Kas, Laba Rugi, Arus Kas, Lainnya, Profil, Pengaturan, Pengguna, Ekspor, Bantuan, dan Tentang.
- `flutter analyze` bersih dan `flutter test` lulus 36 pengujian (terakhir diverifikasi 9 Desember 2026).
- Screenshot hasil emulator tersimpan di `docs/ui-review/`.
- Repository belum memiliki remote Git. Push tidak dapat dilakukan sampai remote ditambahkan oleh pemilik repo.

## Stack dan batas arsitektur

- Flutter/Dart untuk Android. Jangan membuat project baru atau mengganti stack.
- `Provider` menyimpan state keranjang. Repository/service layer dan REST client dipertahankan.
- Supabase Auth menangani sesi. Data bisnis melalui REST API backend terpisah (`tea-time-pos-api`).
- Mode pengembangan (`--dart-define=DEV_MOCK=true`, hanya debug) memakai data sintetis di memori. Jangan menganggap data demo sebagai data produksi.
- Mode produksi membaca konfigurasi dari `.env.staging.json`. File kredensial tidak boleh di-commit.
- Backend bertanggung jawab atas otorisasi final, stok, HPP, kas, laporan, dan audit.

## Perintah penting

```sh
flutter pub get
flutter analyze
flutter test
flutter run -d <device> --dart-define=DEV_MOCK=true
flutter build apk --debug --dart-define=DEV_MOCK=true
flutter build apk --release --dart-define-from-file=.env.staging.json
```

Visual review pada emulator:

```sh
adb devices
python tools/ui_review.py "tap=Masuk" cap=02-beranda
python tools/ui_review.py list
python tools/ui_review.py back down "tap=Produk"
```

Gunakan `ADB_SERIAL` bila emulator bukan `emulator-5580`.

## Peta file

- `lib/main.dart` — bootstrap, splash, konfigurasi, session gate.
- `lib/session.dart` — login Supabase, profil, logout.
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
- `lib/development.dart` — API demo sintetis.
- `docs/design-references/` — lima board final yang mengikat arah visual.
- `docs/ui-review/` — screenshot emulator pembanding.

## Aturan wajib

1. Jangan mengubah technology stack, struktur repository backend, atau memisahkan frontend/backend.
2. Jangan membuat desain alternatif. Semua halaman harus mengacu lima board final.
3. Jangan merusak Provider, REST API, Supabase Auth, permission check, Development Mode, atau Production Mode.
4. Pertahankan perilaku idempotent checkout dan penyimpanan intent di secure storage.
5. Setiap perubahan wajib melewati `flutter analyze` dan `flutter test`.
6. Setelah perubahan visual, jalankan emulator, ambil screenshot, bandingkan dengan board, simpan di `docs/ui-review/`.
7. Jangan mengklaim visual verification tanpa screenshot aktual.
8. Jangan meng-commit kredensial, `.env.*`, `key.properties`, atau file signing.
9. Jangan membuat empty commit atau memanipulasi Git history.
10. Perbarui `docs/PROGRESS.md`, `docs/TASKS.md`, `docs/HANDOFF.md`, dan `docs/CHANGELOG.md` setelah milestone.

## Batasan yang masih terbuka

- Kontrak OpenAPI backend staging belum tersedia; nama field perlu dicocokkan sebelum transaksi nyata.
- Endpoint manajemen pengguna, PATCH pengaturan, ekspor file, dan cetak langsung belum dikonfirmasi.
- Tombol Cetak saat ini menyalin nota sebagai teks; integrasi printer belum ada.
- Thumbnail produk masih ikon placeholder, bukan aset final.
- Remote Git dan kredensial push belum tersedia.

## Tugas berikutnya

Lihat `docs/TASKS.md` bagian **Exact next task**. Prioritaskan verifikasi staging dan pencocokan kontrak API sebelum menambah fitur visual baru.
