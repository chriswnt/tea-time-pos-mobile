# Handoff — Redesign Frontend Tea Time POS

## Startup debug, 10 Desember 2026

Dari root frontend, jalankan `flutter run` dan ketuk **Masuk**. Tanpa define layanan, debug memakai owner demo dan API di memori. Untuk memilih mode secara eksplisit gunakan `.\run_dev.ps1 -Device chrome` atau `.\run_live.ps1 -Device chrome`. Contoh Android dan konfigurasi VS Code tersedia di README.

Layar penyiapan lama muncul saat `AppConfig.read()` mengembalikan null dan `DEV_MOCK` tidak diisi. Pemilihan mode kini dilakukan sebelum inisialisasi Supabase. Konfigurasi live parsial, mode live eksplisit, profile dan release tetap mengikuti validasi layanan. Backend Express pendamping ada di `../teatime_api_be`. Folder `../latihan_webservice_be` berisi aplikasi Flutter mahasiswa.

Startup sampai Beranda diverifikasi di emulator Android API 35 dan Chrome. Lima tab owner dibuka di Chrome. Bukti Android tersimpan di [screenshot Beranda](ui-review/startup-debug-android.png). Uji akun Supabase staging tetap menjadi tugas berikutnya.

## Integrasi backend lokal, 9 Desember 2026

Untuk menjalankan aplikasi dengan akun nyata, ikuti docs/API_CONTRACT.md. Siapkan konfigurasi lokal di kedua repo, migrasi database staging dan profil owner aktif dengan UUID Supabase Auth yang sama. Pengujian lintas repo menggunakan database dan kunci sementara.


Terakhir diperbarui: 9 Desember 2026.

## Ringkasan

Redesign UI berdasarkan lima board final (`docs/design-references/01-beranda.png` … `05-lainnya.png`) sudah diimplementasikan pada seluruh layar utama dan sub-layar. Pekerjaan agent sebelumnya yang belum di-commit (splash, login, bootstrap) dilanjutkan, bukan diulang. Semua alur fungsional (Provider keranjang, Supabase Auth, REST API, permission, idempotent checkout) tetap utuh.

## Yang sudah selesai pada sesi ini

1. Design system `lib/ui/tea_design.dart`: token warna (brown/yellow/sand/cream), tipografi Inter + Cormorant Garamond, komponen `TeaScaffold`, `TeaCard`, `TeaPill`, `TeaIcon`, `ProductThumb`, `QuickAction`, `TeaMenuGroup`, `TeaMenuRow`, `TeaEmpty`, `TeaLoading`, `TeaErrorView`, `TeaPeriodButton`, `TeaSearchField`, `ValueLine`, helper `openTeaBuilder`.
2. Splash dan login sesuai board 1, termasuk "Ingat saya" dengan `flutter_secure_storage` dan validasi form.
3. Beranda: sapaan, periode, kartu pendapatan cokelat, dua metrik, CTA kuning, akses cepat.
4. Notifikasi: filter Semua/Transaksi/Stok/Sistem, peringatan stok dari `/inventory`, transaksi dari `/sales`, navigasi ke nota/penyesuaian stok.
5. Laporan Penjualan: tab Penjualan/Produk/Pelanggan, kartu total, metrik, grafik batang `CustomPainter`, metode pembayaran.
6. Kasir: pencarian, chip kategori, baris produk + stepper, ringkasan keranjang bawah.
7. Keranjang, Checkout, Metode Pembayaran (halaman penuh), Pembayaran Sukses, Nota (bagikan/cetak via clipboard, badge KTM, void owner).
8. Produk: daftar kompak, tambah/ubah, detail produk, resep, kalkulator HPP.
9. Keuangan: kas akhir, pemasukan/pengeluaran, Buku Kas, Laba Rugi, Arus Kas, Laporan Penjualan, Modal; menu operasional (Pembelian, Pengeluaran, Setoran Modal).
10. Lainnya: profil, pengaturan, manajemen pengguna, ekspor (CSV/JSON ke clipboard), bantuan/FAQ, tentang, serta seluruh modul operasional (persediaan, mutasi, pembelian, produksi, modal, anggota, buku kas).
11. API demo (`lib/development.dart`) diperluas: produk berkategori & stok, bahan, inventaris, penjualan, pembelian, produksi, pengeluaran, anggota, modal, mutasi kas, resep, checkout sintetis.
12. Regression test baru `test/redesign_test.dart` (5 skenario).
13. Tooling `tools/ui_review.py` untuk dump UI, tap, scroll, input teks, dan screenshot.

## Verifikasi

- `flutter analyze`: tidak ada issue.
- `flutter test`: 36 test lulus.
- APK debug demo dipasang di `emulator-5580` (Android, 780x1688 override, density 320).
- 36 screenshot di `docs/ui-review/` (`01-login` … `36-arus-kas`).

## Perubahan yang belum di-commit saat handoff dibuat

Tidak ada; seluruh perubahan sesi ini siap di-commit.

## Catatan Git

- Branch `main`, 30 commit sebelum sesi redesign.
- Tidak ada remote. `git remote -v` kosong, sehingga push tidak mungkin dilakukan.
- Repo `.git` dimiliki user sandbox lama; gunakan `git config --global --add safe.directory '<path repo>'` bila Git menolak dengan "dubious ownership".

## Exact next task

1. Cocokkan `docs/API_CONTRACT.md` dengan OpenAPI staging: `/settings` (PATCH), manajemen pengguna, ekspor file, dan endpoint cetak.
2. Verifikasi alur nyata di staging: login Supabase, checkout dengan replay idempotency, 401/403, konflik stok/harga.
3. Ganti thumbnail produk placeholder dengan aset final bila tersedia dari owner.
4. Tambahkan remote dan push setelah pemilik menyediakan URL repository serta kredensial.

## Risiko

- Beberapa field laporan (mis. `cash_in`, `closing_balance`, `gross_profit`) mengikuti pemetaan kontrak saat ini; perlu konfirmasi backend.
- Cetak langsung belum terintegrasi printer; hanya salin teks.
- Data demo sintetis tidak boleh dianggap data produksi.
