# Changelog

## 10 Desember 2026

Debug tanpa define layanan membuka login mock. Ditambahkan launcher PowerShell dan VS Code untuk mock dan live, entry point web, transport REST untuk Chrome, serta akses owner demo ke formulir operasional.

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
