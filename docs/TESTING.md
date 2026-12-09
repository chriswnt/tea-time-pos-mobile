# Hasil dan batas pengujian

Pengujian berjalan pada host Windows menggunakan flutter_test, transport HTTP loopback, penyimpanan aman tiruan, dan data sintetis. Perubahan setiap tahap melewati Flutter analyze dan Flutter test sebelum commit dan push. SHA main di remote diperiksa sebelum tahap berikutnya.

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

Jalankan flutter test untuk seluruh suite. Untuk mereproduksi gambar dokumentasi pada Windows, jalankan flutter test --dart-define=CAPTURE_SCREEN=true test/layout_test.dart. Gambar berasal dari renderer Flutter dan memakai font sistem saat pengambilan.

## Instalasi Android

APK release lokal berhasil dipasang pada emulator Android 35 x86_64. Android melaporkan cold start berhasil dalam 1.677 ms dan pemeriksaan UI menemukan “Tea Time.”, “Point of Sale” dan “Layanan belum dikonfigurasi”. Build menggunakan debug signing lokal tanpa konfigurasi layanan. [Tangkapan layar emulator](android-setup.png)

SHA-256 APK yang dipasang adalah `8718501adcfc6165790d28e1309ebee02f5baa0e464d717186fed09c6e1e72ae`.

## Belum diverifikasi

Backend staging, OpenAPI final, akun uji, perangkat Android fisik, dan umpan balik owner belum tersedia saat pengujian. Uji perangkat harus mencakup restore sesi Supabase, alur pembayaran terputus, perubahan stok bersamaan, snapshot, pemindahan kas, dan konfirmasi operator. APK lokal tanpa konfigurasi hanya menampilkan status penyiapan.

## Pekerjaan tersisa

Pencocokan field/permission terhadap API, konfirmasi sumber kategori pengeluaran dan validasi lintas modul masih perlu dituntaskan. Penerimaan dan pembayaran pembelian, validasi posting produksi/stok/modal pada backend, rekonsiliasi agregat laporan P1, unggahan lampiran, ekspor, administrasi pengguna dan rekonsiliasi P2 belum dirilis. UAT pemilik dan kasir serta signing distribusi masih terbuka.







