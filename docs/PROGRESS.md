# Progres proyek

## Milestone terakhir — 9 Desember 2026

**Redesign lima board final (selesai).**

- Design system baru di `lib/ui/tea_design.dart` menggantikan token lama.
- Lima tab (`Beranda`, `Kasir`, `Produk`, `Keuangan`, `Lainnya`) dirombak sesuai board.
- Sub-layar: notifikasi, analitik, keranjang, checkout, metode pembayaran, sukses, nota, detail produk, resep, HPP, buku kas, laba rugi, arus kas, modal, profil, pengaturan, pengguna, ekspor, bantuan, tentang.
- Daftar/form generik (`records.dart`) diberi kartu, badge status, subtitle kontekstual, pencarian, dan paginasi konsisten.
- API demo diperluas agar seluruh layar dapat diuji tanpa backend.
- Tooling review dipindah ke `tools/ui_review.py` (sebelumnya di `build/` yang di-ignore).

**Pengujian**

- `flutter analyze`: bersih.
- `flutter test`: 36 lulus (31 lama + 5 baru di `test/redesign_test.dart`).
- Emulator `emulator-5580` (Android): APK debug demo dipasang dan seluruh alur utama diuji manual.
- 36 screenshot tersimpan di `docs/ui-review/`.

**Temuan dan perbaikan**

- Overflow teks 200% pada baris pencarian kasir, tombol lanjutkan, dan aksi dashboard diperbaiki.
- Assertion Material pada `ListTile` di dalam kartu diperbaiki dengan menjadikan `TeaCard` sebagai `Material`.
- Double appbar pada halaman Pengaturan/Pengguna/Ekspor/Bantuan/Tentang dan Laporan Penjualan diperbaiki via `openTeaBuilder`.
- Tombol Cetak/Bagikan pada nota ditambahkan (clipboard) dan badge KTM ditampilkan.

## Sebelumnya

30 commit berisi fondasi fungsional: auth/session, REST client, katalog, keranjang, checkout idempotent, nota & void, produk, bahan, resep & HPP, laporan, pengeluaran, Pembelian, produksi, inventaris, modal & buku kas, pengaturan, serta pengujian per modul. Detail per commit ada di `git log`.

## Status dokumentasi

- `AGENTS.md`, `docs/HANDOFF.md`, `docs/PROJECT_CONTEXT.md`, `docs/PROGRESS.md`, `docs/TASKS.md`, `docs/CHANGELOG.md`, `docs/UI_GUIDELINES.md` diperbarui pada milestone ini.
