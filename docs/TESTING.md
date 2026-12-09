# Hasil dan batas pengujian

Pengujian berjalan pada host Windows menggunakan flutter_test, transport HTTP loopback, penyimpanan aman tiruan, dan data sintetis. Perubahan setiap tahap melewati `flutter analyze` dan `flutter test`. Verifikasi visual memakai emulator Android dengan APK debug demo.

## Cakupan otomatis (36 test)

| Skenario | Bukti |
|---|---|
| URL berversi, aturan HTTP debug, token Bearer, envelope JSON | config_test, api_test |
| Bootstrap tanpa konfigurasi dan validasi login | widget_test, login_test |
| Pencabutan izin saat detail terbuka | permission_refresh_test |
| CRUD data demo, validasi produk dan akses modul opsional | development_test, record_test, operations_test |
| Batas stok, qty nol, subtotal dan diskon per botol | cart_test, checkout_test |
| Pemulihan intent dari penyimpanan, timeout, replay dengan payload dan kunci sama | recovery_test |
| Nota dari snapshot server uji, jam kosong dan perlindungan void | sale_test |
| Pembalikan pengeluaran memerlukan alasan dan menampilkan status terbaru | expense_detail_test |
| Pilihan anggota setoran melintasi beberapa halaman API | capital_test |
| Pembelian, produksi, stok fisik | purchase_test, batch_test, inventory_test |
| Laporan arus kas membaca agregat API dan menandai saldo kosong | financial_report_test |
| Filter metode pembayaran di riwayat dan reset query | filter_test |
| Edit resep tersimpan mempertahankan versi dan komposisi | recipe_test |
| Tanggal pengeluaran, nominal, kontribusi negatif, tren dengan nilai kosong | finance_test, pricing_test, report_sections_test |
| Alur katalog hingga keranjang pada 320, 360, 390, 640 dp dengan teks 200% | layout_test |
| Format rupiah dan pembatasan peran | workspace_test |
| Beranda demo, checkout QRIS, diskon KTM, tambah produk, single-appbar | redesign_test |

Jalankan `flutter test` untuk seluruh suite. Untuk mereproduksi `docs/catalog-demo.png`, jalankan `flutter test --dart-define=CAPTURE_SCREEN=true test/layout_test.dart`.

## Verifikasi manual pada emulator (9 Desember 2026)

APK debug dipasang di `emulator-5580` (Android, override 780x1688, density 320). Alur yang dijalankan dan diambil screenshot-nya:

1. Splash dan login demo (`01-login.png`).
2. Beranda dengan ringkasan pendapatan, metrik, CTA, akses cepat (`02-beranda.png`).
3. Notifikasi dengan filter dan peringatan stok (`03-notifikasi.png`).
4. Laporan penjualan dengan grafik dan metode pembayaran (`04-analitik.png`).
5. Kasir, keranjang, KTM, checkout, metode pembayaran, pembayaran tunai, sukses, nota (`05`–`13`).
6. Produk, detail, resep, HPP (`14`–`17`).
7. Keuangan, buku kas, modal, laba rugi, arus kas (`18`, `19`, `26`, `35`, `36`).
8. Lainnya, profil, pengguna, ekspor, bantuan, tentang (`20`, `27`–`31`).
9. Persediaan, pembelian, produksi, pengeluaran, riwayat, bahan baku (`22`–`25`, `33`, `34`).
10. Form tambah produk (`32`).

Pembayaran tunai Rp30.000 dengan uang Rp50.000 menghasilkan kembalian Rp20.000 dan transaksi `TRX-00244` berstatus POSTED; keranjang dikosongkan setelah sukses. Ekspor menyalin CSV ke clipboard dan menampilkan snackbar.

## Belum diverifikasi

Backend staging, OpenAPI final, akun uji, perangkat Android fisik, printer thermal, dan umpan balik owner belum tersedia. Uji perangkat harus mencakup restore sesi Supabase, alur pembayaran terputus, perubahan stok bersamaan, snapshot, pemindahan kas, dan konfirmasi operator.

## Pekerjaan tersisa

Pencocokan field/permission terhadap API, konfirmasi endpoint pengaturan/pengguna/ekspor, validasi lintas modul, dan integrasi cetak masih terbuka. Lihat `docs/TASKS.md`.
