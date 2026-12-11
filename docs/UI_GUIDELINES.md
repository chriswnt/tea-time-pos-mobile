# Tampilan Tea Time

Tema Material 3 memakai latar krem `#FAF7F0`, permukaan putih, teks `#26231F`, aksi utama cokelat `#503729`, dan aksen kuning `#E7CB16`. Judul dan wordmark memakai Cormorant Garamond; antarmuka memakai Inter. Lima board di `docs/design-references/` adalah acuan visual tunggal.

## Komponen bersama

- `TeaScaffold` — appbar cokelat, `SafeArea` bawah.
- `TeaCard` — permukaan putih radius 12, garis `#E5DFD5`, mendukung `onTap`.
- `TeaPill` — badge status (sukses, peringatan, bahaya, netral, gelap).
- `TeaIcon`, `ProductThumb` — ikon dalam kotak pasir.
- `QuickAction` — pintasan akses cepat di Beranda.
- `TeaMenuGroup` / `TeaMenuRow` — daftar menu bergaris pemisah.
- `TeaEmpty`, `TeaLoading`, `TeaErrorView` — status daftar.
- `TeaPeriodButton` + `pilihPeriode` — periode Hari ini/Kemarin/Bulan ini/kustom.
- `TeaSearchField`, `ValueLine`, `SectionHeader`.

## Aturan tampilan

- Gunakan `SafeArea` pada layar operasional dan daftar bergulir untuk formulir.
- Setiap aksi memiliki label teks; tooltip hanya untuk ikon.
- Nominal memakai `rupiah()`; nilai yang belum diketahui ditampilkan sebagai "Belum dikonfigurasi", nol terkonfirmasi tetap `Rp0`.
- Tanggal tampil dalam bahasa Indonesia (`tanggal`, `tanggalPendek`, `periodeRingkas`).
- Tab berganti tanpa mengosongkan keranjang (Provider tetap hidup; tab di-lazy-load).
- Detail memakai Navigator milik sesi; halaman yang sudah ber-`Scaffold` dibuka via `openTeaBuilder` agar tidak terjadi appbar ganda.
- Status transaksi dan dokumen memakai `TeaPill` dengan warna konsisten.
- Jangan menambah halaman atau pola visual di luar lima board tanpa persetujuan pemilik.

## Verifikasi visual

1. Jalankan `flutter build apk --debug` (default live) atau tambahkan `--dart-define-from-file` untuk alamat lain, lalu pasang di emulator.
2. Gunakan `python tools/ui_review.py` untuk navigasi dan screenshot.
3. Simpan screenshot di `docs/ui-review/` dengan nama `NN-nama-halaman.png` atau `live-*.png` untuk verifikasi live.
4. Bandingkan dengan board terkait sebelum menyatakan selesai.
5. Jangan memakai data demo runtime; empty state harus terlihat benar pada database kosong.
