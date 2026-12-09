# Integrasi Flutter dan Tea Time POS API

Kontrak server terdapat di `../teatime_api_be/docs/openapi.yaml`. Klien Flutter menggunakan `TeaTimeApi` untuk menerjemahkan payload dan respons REST ke model layar.

## Menjalankan dengan Supabase

1. Siapkan proyek Supabase dan database staging untuk backend. Di direktori backend, isi `.env` lokal berdasarkan `.env.example`. Gunakan `DATABASE_URL`, `SUPABASE_URL` dan konfigurasi verifikasi JWT yang sesuai dengan proyek. Jalankan migrasi pada database staging yang dituju sesuai panduan backend. Jalankan `npm start`.
2. Siapkan satu pengguna Supabase Auth terverifikasi dengan profil aktif di tabel `profiles`. Kolom `id` harus sama dengan UUID pengguna Auth. Owner pertama perlu diprovisikan oleh pengelola database. Owner dapat menautkan akun kasir dan finance terverifikasi dari halaman Pengguna.
3. Di direktori Flutter, isi file lokal `.env.staging.json` seperti contoh berikut. Gunakan publishable key atau anon key proyek yang sama. Rahasia server dan koneksi database disimpan di backend.

```json
{
  "API_BASE_URL": "http://10.0.2.2:3000/api/v1",
  "SUPABASE_URL": "https://PROJECT_REF.supabase.co",
  "SUPABASE_ANON_KEY": "PUBLIC_KEY"
}
```

4. Jalankan `flutter run -d emulator-5580 --dart-define-from-file=.env.staging.json`. Alamat 10.0.2.2 mengarah ke komputer host dari emulator Android. Pada perangkat fisik atau build release, isi API_BASE_URL dengan alamat HTTPS backend yang dapat dijangkau. Mode demo diaktifkan terpisah dengan DEV_MOCK=true pada build debug.
5. Masuk menggunakan email dan kata sandi akun uji. Login Supabase menghasilkan access token. API memverifikasi token dan memeriksa profil aktif untuk setiap request bisnis. Flutter memuat /me dan pengaturan, menyesuaikan menu dengan izin server, lalu mengambil data melalui API.

## Pemetaan fitur

| Fitur | Resource relatif terhadap API_BASE_URL |
|---|---|
| Profil dan hak akses | GET /me, GET /settings |
| Staf | GET dan POST /users khusus owner. POST menautkan email Supabase terverifikasi, mencatat audit dan menolak profil duplikat. |
| Katalog dan bahan | /products, /ingredients. Filter produk menggunakan is_active. Ketersediaan memakai availability. |
| Kasir dan nota | /sales/checkout, /sales, /sales/{id}, /sales/{id}/void. Checkout menyimpan intent dan memakai UUID yang sama saat diulang. |
| Resep dan HPP | /products/{id}/recipes, /products/{id}/cost-history, /recipes/{id}, /recipes/{id}/calculate dan /approve. Persetujuan memakai revision dan fingerprint hasil perhitungan. |
| Operasional | /inventory, /inventory/movements, /inventory/adjustments, /purchases, /purchases/{id}/receive, /purchases/{id}/payments, /production dan /production/{id}/post |
| Keuangan | /expenses, /expenses/{id}/post, /expenses/{id}/reverse, /expense-categories, /members, /capital, /cash/accounts, /cash/movements |
| Ringkasan dan laporan | /dashboard, /reports/sales, /reports/profit-loss, /reports/cash-flow, /reports/capital |
| Pengaturan dan ekspor | PATCH /settings memakai expected_revision. GET /reports/export menghasilkan CSV agregat. Ekspor baris transaksi, produk dan pengeluaran membaca halaman REST hingga selesai. |

Setoran modal melalui form memakai bulan tanggal setoran sebagai allocation_period. Pencetakan nota masih menggunakan clipboard.

## Pengujian integrasi lokal

Jalankan `flutter test --no-pub test/backend_integration_test.dart` dengan Node dan dependensi backend terpasang. Secara default pengujian membaca repo saudara `../teatime_api_be`. Variabel TEATIME_BE_DIR dapat menunjuk lokasi lain. Pengujian membuat database PGlite sementara dan JWT bertanda tangan dengan kunci acak per proses. Pengujian login ke Supabase staging memerlukan konfigurasi dan akun uji tersendiri.
