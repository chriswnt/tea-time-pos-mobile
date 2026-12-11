# Daftar tugas

## Exact next task

Isi master data melalui UI owner di staging: produk, bahan, resep/HPP, akun kas, dan saldo awal yang disetujui owner. Setelah akun kas tersedia, jalankan satu checkout uji terkontrol, void dengan alasan jelas, lalu cocokkan buku kas dan laporan.

## Prioritas tinggi

- [ ] Konfigurasi akun kas dan saldo awal (opening cash) sesuai persetujuan owner.
- [ ] Konfigurasi opening stock atau kebijakan stok yang disetujui owner.
- [ ] Verifikasi Android Emulator dengan `API_BASE_URL=http://10.0.2.2:3000/api/v1`.
- [ ] Verifikasi perangkat Android fisik dengan IP LAN atau backend HTTPS.
- [ ] Sediakan remote Git frontend lalu push milestone.

## Prioritas menengah

- [ ] Integrasi printer thermal atau berbagi PDF untuk nota.
- [ ] Ganti ikon produk placeholder dengan aset final.
- [ ] Tambah tab pelanggan pada laporan jika backend menyediakan data.
- [ ] Perluas pengujian live untuk checkout setelah data uji disetujui.
- [ ] Uji cold start dan pemulihan sesi di perangkat fisik.

## Blocker

- Database live belum memiliki produk, bahan, akun kas, saldo awal, atau transaksi.
- Remote Git frontend belum tersedia sehingga push belum dapat dilakukan.
- Kebijakan KTM, refund, opening stock, dan opening cash menunggu keputusan owner.
- Backend live sudah dimigrasikan dan verifier JWKS/HS256 sudah diperbaiki.

## Selesai pada milestone live-only (10 Desember 2026)

- [x] `flutter run` berjalan tanpa flag: default live publik, override opsional.
- [x] Hapus Development/Mock Mode, owner demo, data sintetis runtime, dan fallback lokal.
- [x] Pindahkan fixture mock ke `test/support/mock_api.dart`.
- [x] Startup baru: validasi konfigurasi, Supabase init, health check, retry, session gate.
- [x] Bersihkan `DEV_MOCK` dari env, script, dan VS Code launch.
- [x] Provisi tiga akun Supabase Auth dengan peran OWNER, CASHIER, FINANCE.
- [x] Terapkan migration backend ke Supabase live.
- [x] Perbaiki verifier backend untuk token ES256/JWKS.
- [x] Tes live login tiga peran, profil, empty state, laporan, CRUD produk, error, logout.
- [x] Verifikasi UI live Chrome dan simpan screenshot `live-*.png`.
- [x] `flutter analyze` bersih dan `flutter test` lulus 38 test.

## Selesai sebelumnya

- [x] Design system dan tema lima board.
- [x] Splash, login, beranda, notifikasi, analitik.
- [x] Kasir, keranjang, checkout, metode pembayaran, sukses, nota.
- [x] Produk, detail, resep, HPP.
- [x] Keuangan, buku kas, laba rugi, arus kas, modal, pembelian, pengeluaran.
- [x] Lainnya, profil, pengaturan, pengguna, ekspor, bantuan, tentang.
- [x] Regression test UI redesign.
- [x] Dokumentasi handoff dan konteks proyek.
