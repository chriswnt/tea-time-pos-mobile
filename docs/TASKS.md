# Daftar tugas

## Exact next task

Cocokkan kontrak API klien dengan OpenAPI staging sebelum menyentuh fitur visual baru:

1. Bandingkan `docs/API_CONTRACT.md` dengan OpenAPI staging untuk `/me`, `/products`, `/sales`, `/sales/checkout`, `/reports/*`, `/settings`, `/inventory`, `/purchases`, `/production`, `/capital`, `/members`, `/cash/movements`.
2. Perbaiki nama field yang berbeda (contoh: `cash_in`/`cash_out`, `closing_balance`, `gross_profit`, `operating_expenses`).
3. Uji alur nyata di staging: login Supabase, 401 refresh, 403 permission, konflik stok/harga, replay idempotency.

## Prioritas tinggi

- [ ] Konfirmasi endpoint PATCH pengaturan; saat ini halaman Pengaturan hanya baca + muat ulang.
- [ ] Konfirmasi endpoint manajemen pengguna; halaman Pengguna masih informatif.
- [ ] Konfirmasi endpoint ekspor file; saat ini ekspor menyalin CSV/JSON ke clipboard.
- [ ] Integrasi printer thermal atau berbagi PDF untuk nota.
- [ ] Ganti ikon produk placeholder dengan aset final.

## Prioritas menengah

- [ ] Tambah tab pelanggan pada laporan jika backend menyediakan data.
- [ ] Tambahkan foto produk pada detail dan katalog bila aset tersedia.
- [ ] Uji di perangkat Android fisik dan ukur cold start.
- [ ] Perluas `test/redesign_test.dart` untuk notifikasi, analitik, dan buku kas.

## Blocker

- Remote Git belum tersedia; push tidak dapat dilakukan.
- `.env.staging.json` dan akun uji staging belum tersedia.
- OpenAPI backend belum tersedia untuk dicocokkan.

## Selesai pada milestone ini

- [x] Design system dan tema lima board.
- [x] Splash, login, beranda, notifikasi, analitik.
- [x] Kasir, keranjang, checkout, metode pembayaran, sukses, nota.
- [x] Produk, detail, resep, HPP.
- [x] Keuangan, buku kas, laba rugi, arus kas, modal, pembelian, pengeluaran.
- [x] Lainnya, profil, pengaturan, pengguna, ekspor, bantuan, tentang.
- [x] Regression test UI redesign.
- [x] Dokumentasi handoff dan konteks proyek.
