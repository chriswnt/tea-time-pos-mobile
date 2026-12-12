# Hasil dan batas pengujian

Pengujian berjalan pada host Windows menggunakan `flutter_test`, transport HTTP loopback, dan backend Express lokal. Runtime tidak lagi memakai data demo; fixture sintetis hanya ada di `test/support/mock_api.dart`.

## Ringkasan terakhir (11 Desember 2026)

- `flutter analyze`: bersih.
- `flutter test`: 49 lulus; 6 tes live dilewati bila kredensial tidak tersedia.
- Live test tiga peran: lulus.
- Verifikasi Chrome live dengan backend dan Supabase asli: lulus.

## Cakupan otomatis (49 test)

| Skenario | Bukti |
|---|---|
| Default live tersedia tanpa dart-define dan override menang | config_test |
| URL berversi, aturan HTTP debug, token Bearer, envelope JSON | config_test, api_test |
| Startup tanpa konfigurasi menampilkan instruksi, validasi login | startup_test, widget_test, login_test |
| Pencabutan izin saat detail terbuka | permission_refresh_test |
| CRUD fixture mock, validasi produk, akses modul opsional | mock_api_test, record_test, operations_test |
| Batas stok, qty nol, subtotal dan diskon per botol | cart_test, checkout_test |
| Pemulihan intent, timeout, replay dengan payload dan kunci sama | recovery_test |
| Nota dari snapshot server uji, jam kosong dan perlindungan void | sale_test |
| Pembalikan pengeluaran memerlukan alasan | expense_detail_test |
| Pilihan anggota setoran melintasi beberapa halaman | capital_test |
| Pembelian, produksi, stok fisik | purchase_test, batch_test, inventory_test |
| Laporan arus kas dan saldo kosong | financial_report_test |
| Filter metode pembayaran dan reset query | filter_test |
| Edit resep tersimpan mempertahankan versi | recipe_test |
| Tanggal pengeluaran, nominal, tren nilai kosong | finance_test, pricing_test, report_sections_test |
| Katalog hingga keranjang pada 320–640 dp, teks 200% | layout_test |
| Format rupiah dan pembatasan peran | workspace_test |
| Beranda, checkout QRIS, KTM, tambah produk, single-appbar | redesign_test |
| Daftar 0/20/21 catatan, empty state, FAB lingkaran, pull-to-refresh, akses hanya-baca | records_list_test |
| Router Express + PGlite: tiga peran, akses, CRUD, checkout idempotent, resep/HPP, pembelian, pengeluaran, laporan | backend_integration_test |

## Tes live opt-in

```powershell
$env:TEATIME_OWNER_EMAIL='owner@teatime.id'
$env:TEATIME_OWNER_PASSWORD='<rahasia>'
$env:TEATIME_CASHIER_EMAIL='kasir@teatime.id'
$env:TEATIME_CASHIER_PASSWORD='<rahasia>'
$env:TEATIME_FINANCE_EMAIL='finance@teatime.id'
$env:TEATIME_FINANCE_PASSWORD='<rahasia>'
flutter test test/live_backend_test.dart
```

Hasil 10 Desember 2026:

| Skenario | Status |
|---|---|
| Login Supabase asli owner dan `/me` | Lulus |
| Login kasir dan finance, peran serta izin server | Lulus |
| Produk kosong (empty state) dan empat laporan | Lulus |
| CRUD produk via backend dan cleanup | Lulus |
| Logout mencabut refresh token | Lulus |
| Token tidak valid → 401, koneksi gagal → `ApiError(0)` | Lulus |

## Verifikasi UI live Chrome

Build web debug tanpa define, disajikan lokal, lalu diuji melalui Chrome DevTools Protocol:

- Login owner → Beranda menampilkan `Owner Tea Time`, pendapatan `Rp0`, transaksi `0`, pengeluaran `—`.
- Lima tab owner: Beranda, Kasir, Produk, Keuangan, Lainnya.
- Kasir kosong: "Belum ada produk aktif."
- Produk kosong: "Belum ada produk."
- Keuangan kosong: kas/pemasukan/pengeluaran `—`.
- Profil: nama, peran owner, email, ID pengguna, jumlah izin, tombol Keluar.
- Logout kembali ke layar Masuk.
- Login kasir: tab Kasir/Riwayat/Profil, katalog kosong.
- Login finance: Beranda/Riwayat/Keuangan/Profil, tanpa CTA transaksi.
- Session restore: reload halaman setelah login owner mengembalikan Beranda dan nama akun tanpa login ulang (`live-session-restored.png`).
- No-flag startup: `flutter build web --debug` tanpa `--dart-define` menampilkan login dan berhasil masuk sebagai owner memakai default `lib/config.dart` (`live-startup-default.png`, `live-dashboard-default.png`).
- Screenshot: `docs/ui-review/live-startup-default.png`, `live-dashboard-default.png`, `live-login.png`, `live-dashboard-empty.png`, `live-tab-kasir.png`, `live-tab-produk.png`, `live-tab-keuangan.png`, `live-tab-lainnya.png`, `live-profile.png`, `live-cashier.png`, `live-finance.png`, `live-logout.png`, `live-session-restored.png`, `live-error-state.png`.
- Error state backend tidak tersedia: build debug dengan `API_BASE_URL=http://127.0.0.1:9/api/v1` menampilkan pesan "Tidak dapat terhubung ke layanan Tea Time" dan tombol **Coba lagi** (`live-error-state.png`).

## Tidak dijalankan / belum diverifikasi

- Checkout live pada database owner sengaja tidak dijalankan agar tidak meninggalkan transaksi uji. Jalur checkout diuji pada Express + PGlite terisolasi (`test/backend_integration_test.dart`).
- Android Emulator dan perangkat fisik belum diuji pada milestone ini; tidak ada emulator terhubung saat verifikasi.
- Printer thermal, ekspor file langsung, dan cetak PDF belum tersedia.
- Database live masih kosong; pengujian alur berisi data menunggu master data owner.

## Pekerjaan tersisa

Isi master data, konfigurasi akun kas/opening balance, verifikasi Android, dan sediakan remote Git. Lihat `docs/TASKS.md`.
