# Daftar tugas

## Exact next task

Jalankan login Supabase di staging untuk owner, kasir dan finance menggunakan konfigurasi lokal sesuai docs/API_CONTRACT.md. Verifikasi checkout, replay setelah timeout, pencabutan akses dan perubahan pengaturan pada perangkat Android.

## Prioritas tinggi

- [ ] Integrasi printer thermal atau berbagi PDF untuk nota.
- [ ] Ganti ikon produk placeholder dengan aset final.

## Prioritas menengah

- [ ] Tambah tab pelanggan pada laporan jika backend menyediakan data.
- [ ] Tambahkan foto produk pada detail dan katalog bila aset tersedia.
- [ ] Uji di perangkat Android fisik dan ukur cold start.
- [ ] Perluas `test/redesign_test.dart` untuk notifikasi, analitik, dan buku kas.

## Blocker

- Akun dan koneksi staging untuk transaksi nyata masih perlu diverifikasi.
- Verifikasi deployment staging menunggu konfigurasi dan akun uji. Kontrak lokal tersedia di ../teatime_api_be/docs/openapi.yaml.

## Selesai pada milestone ini

- [x] Startup mock otomatis di debug, launcher mock/live dan verifikasi Chrome/Android (10 Desember 2026).

- [x] Design system dan tema lima board.
- [x] Splash, login, beranda, notifikasi, analitik.
- [x] Kasir, keranjang, checkout, metode pembayaran, sukses, nota.
- [x] Produk, detail, resep, HPP.
- [x] Keuangan, buku kas, laba rugi, arus kas, modal, pembelian, pengeluaran.
- [x] Lainnya, profil, pengaturan, pengguna, ekspor, bantuan, tentang.
- [x] Regression test UI redesign.
- [x] Dokumentasi handoff dan konteks proyek.
