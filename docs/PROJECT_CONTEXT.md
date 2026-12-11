# Konteks proyek

Tea Time POS adalah aplikasi kasir internal Android berbasis Flutter untuk usaha minuman Tea Time. Frontend ini adalah satu bagian dari dua repository: UI mobile (repo ini) dan backend REST terpisah `tea-time-pos-api`. Supabase Auth menangani sesi; seluruh data bisnis dibaca dan ditulis melalui REST API dengan Bearer token.

## Tujuan

1. Mempercepat transaksi kasir: pilih produk, keranjang, diskon KTM, pembayaran, nota digital.
2. Menyediakan data keuangan dan operasional dari satu sumber server, bukan hardcode.
3. Memudahkan owner mengelola produk, bahan, resep, HPP, persediaan, pembelian, produksi, modal, dan laporan.

## Batas tanggung jawab

| Area | Frontend (repo ini) | Backend (`tea-time-pos-api`) |
|---|---|---|
| UI & navigasi | Ya | — |
| State keranjang (Provider) | Ya | — |
| Validasi awal form | Ya | Validasi final |
| Sesi Supabase Auth | Ya | — |
| Stok, harga, HPP, kas | Tampilan + intent | Otoritas dan perhitungan |
| Idempotency checkout | Menyimpan & mengirim intent | Deduplikasi dan hasil |
| Laporan | Visualisasi respons | Agregasi |

## Teknologi

- Flutter 3.47/Dart 3.13, Material 3, Provider, `flutter_secure_storage`, `uuid`, `supabase_flutter`.
- Tidak ada WebView, tidak ada database lokal, tidak ada Express di repo ini.

## Mode runtime

- **Live-only**: `flutter run` langsung memakai konfigurasi publik default. Membaca `API_BASE_URL`, `SUPABASE_URL`, `SUPABASE_ANON_KEY` (nilai default di `lib/config.dart`, dapat ditimpa dengan `--dart-define`); startup melakukan validasi konfigurasi, inisialisasi Supabase, health check backend, lalu session gate.
- Tidak ada Development/Mock Mode. Tidak ada data demo, owner demo, atau fallback lokal.
- Tanpa konfigurasi, aplikasi menampilkan pesan konfigurasi yang jelas; bila backend tidak dapat dijangkau, tampil error state dengan tombol **Coba lagi**.
- Supabase Auth menangani sesi; seluruh data bisnis melalui REST API dan tidak ada akses langsung ke tabel Supabase dari frontend.

## Arah visual

Lima board final di `docs/design-references/` adalah satu-satunya acuan visual:

1. Beranda & akses utama (splash, login, dashboard, notifikasi, analitik).
2. Kasir & transaksi (produk, keranjang, checkout, metode bayar, sukses, nota, riwayat, detail).
3. Produk & operasional (daftar produk, tambah produk, bahan baku, resep, HPP, inventaris, produksi, riwayat produksi).
4. Keuangan & laporan (ringkasan, pembelian, pengeluaran, modal, buku kas, laba rugi, laporan penjualan, arus kas).
5. Lainnya & pengaturan (menu, profil, pengaturan usaha, pengguna, ekspor, bantuan, tentang).

Palet: cokelat `#503729`, kuning `#E7CB16`, pasir `#EDE1C8`, krem `#FAF7F0`, tinta `#26231F`. Judul memakai Cormorant Garamond, antarmuka Inter.

## Prinsip kerja

- Jangan mengubah stack, struktur backend, atau memisahkan frontend/backend.
- Jangan membuat desain alternatif di luar lima board.
- Jangan menambahkan kembali mock mode atau data demo runtime.
- Jangan merusak Provider, REST API, Supabase Auth, permission check, health check, atau idempotent checkout.
- Setiap perubahan melewati `flutter analyze` dan `flutter test`.
- Setiap perubahan visual diverifikasi dengan screenshot aktual di `docs/ui-review/`.

## Dokumen terkait

- `AGENTS.md` — aturan kerja agent.
- `docs/HANDOFF.md` — status terakhir dan tugas berikutnya.
- `docs/PROGRESS.md` — catatan progres per milestone.
- `docs/TASKS.md` — daftar pekerjaan terbuka.
- `docs/CHANGELOG.md` — riwayat perubahan.
- `docs/UI_GUIDELINES.md` — pedoman tampilan.
- `docs/API_CONTRACT.md` — pemetaan API yang dipakai klien.
- `docs/TESTING.md` — hasil pengujian dan batasannya.
- `docs/GUIDE.md` — panduan pengguna.
