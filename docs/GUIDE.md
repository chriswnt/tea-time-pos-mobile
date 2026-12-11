# Panduan pengguna

## Kasir

1. Masuk menggunakan akun internal. Centang **Ingat saya** agar email tersimpan di penyimpanan aman perangkat.
2. Di tab **Kasir**, cari nama atau SKU, pilih kategori, lalu atur jumlah botol dengan tombol + dan −.
3. Buka **Keranjang** untuk memeriksa subtotal. Aktifkan **Diskon KTM** hanya jika pembeli memenuhi ketentuan usaha; diskon dihitung per botol sesuai kebijakan server.
4. Tekan **Lanjutkan** menuju **Checkout**, lalu **Pilih Metode Pembayaran**.
5. Untuk **Tunai**, masukkan uang diterima dan periksa kembalian. Untuk **QRIS** atau **Transfer Bank**, verifikasi dana lalu centang konfirmasi.
6. Tekan **Bayar**. Layar **Transaksi Berhasil** menampilkan nomor dan total dari server. Gunakan **Lihat Nota** untuk rincian, **Bagikan** untuk menyalin teks, atau **Transaksi Baru**.
7. Jika koneksi terputus, buka **Periksa pembayaran tertunda** di Kasir dan tekan **Ulangi transaksi yang sama**. Jangan membuat transaksi baru untuk pesanan yang sama.
8. **Riwayat** menampilkan transaksi sesuai izin. Owner dapat membatalkan transaksi dengan alasan.

## Owner

- **Produk**: tambah, ubah, atau nonaktifkan produk; buka detail untuk melihat SKU, volume, stok, dan HPP aktif.
- **Resep Produksi**: lihat komposisi, buat/ubah draf, hitung HPP, lalu setujui. Server menentukan HPP final.
- **Hitung HPP** (akses cepat Beranda): memilih produk dan menampilkan biaya bahan, hasil batch, serta HPP per botol.
- **Keuangan**: ringkasan kas, Buku Kas, Laba Rugi, Arus Kas, Laporan Penjualan, Modal, Pembelian, Pengeluaran, dan Setoran Modal.
- **Lainnya**: profil, pengaturan usaha (baca), manajemen pengguna (informasi peran), ekspor CSV/JSON ke clipboard, bantuan/FAQ, tentang, serta modul persediaan, produksi, dan buku kas.

## Notifikasi dan analitik

Ikon lonceng membuka **Notifikasi** (filter Semua/Transaksi/Stok/Sistem). Ikon grafik membuka **Laporan Penjualan** dengan tab Penjualan, Produk, dan Pelanggan. Pilih periode Hari ini, Kemarin, Bulan ini, atau rentang kustom.

## Koneksi layanan

Aplikasi selalu memakai backend Tea Time dan Supabase Auth. Jalankan `flutter run` tanpa argumen; konfigurasi publik default sudah tersedia dan hanya perlu ditimpa untuk staging atau perangkat lain. Tidak ada mode data sintetis. Jika backend tidak dapat dijangkau, aplikasi menampilkan error dengan tombol **Coba lagi**; jika daftar masih kosong, empty state ditampilkan sampai owner mengisi master data.

Akun uji: `owner@teatime.id`, `kasir@teatime.id`, dan `finance@teatime.id`. Kata sandi dibagikan melalui kanal privat. Ganti kata sandi sebelum go-live.
