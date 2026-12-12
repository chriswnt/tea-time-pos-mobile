# Integrasi Flutter dan Tea Time POS API

Kontrak server terdapat di `../teatime_api_be/docs/openapi.yaml`. Klien Flutter menggunakan `TeaTimeApi` untuk menerjemahkan payload dan respons REST ke model layar. Runtime tidak memiliki mock mode; semua data bisnis berasal dari backend.

## Menjalankan dengan Supabase

1. Siapkan proyek Supabase dan database staging untuk backend. Di direktori backend, isi `.env` lokal berdasarkan `.env.example`. Gunakan `DATABASE_URL`, `SUPABASE_URL`, dan konfigurasi verifikasi JWT yang sesuai dengan proyek. Jalankan `npm run migrate`, lalu `npm start`.
2. Verifier backend harus mendukung token Supabase terbaru. Proyek ini memakai signing key asimetris (ES256) sehingga `SUPABASE_URL` harus tersedia agar JWKS dapat dibaca. Verifier tetap menerima HS256 legacy bila `SUPABASE_JWT_SECRET` diisi. Kombinasi keduanya didukung.
3. Siapkan pengguna Supabase Auth terverifikasi dengan profil aktif di tabel `profiles`. Kolom `id` harus sama dengan UUID pengguna Auth. Owner pertama diprovisikan oleh pengelola database; owner dapat menautkan akun kasir dan finance dari halaman Pengguna.
4. Konfigurasi client publik sudah menjadi default di `lib/config.dart`. Build release memakai `https://tea-time-pos-api.onrender.com/api/v1`; debug memakai backend lokal dan proyek Supabase. File `.env.staging.json` hanya diperlukan untuk menimpa alamat/kunci pada environment lain. Rahasia server dan koneksi database tetap hanya di backend.

```json
{
  "API_BASE_URL": "http://127.0.0.1:3000/api/v1",
  "SUPABASE_URL": "https://PROJECT_REF.supabase.co",
  "SUPABASE_ANON_KEY": "PUBLIC_KEY"
}
```

5. Jalankan `flutter run` atau `flutter run -d chrome` untuk development lokal. Android Emulator non-web otomatis memakai `http://10.0.2.2:3000/api/v1`. Untuk menguji backend Render dari debug tanpa USB/ADB reverse, jalankan `.\run_live.ps1 -Production -Device <device>`. Tidak ada lagi `DEV_MOCK`.
6. Masuk menggunakan email dan kata sandi akun uji. Login Supabase menghasilkan access token. API memverifikasi token dan memeriksa profil aktif untuk setiap request bisnis. Flutter memuat `/me` dan pengaturan, menyesuaikan menu dengan izin server, lalu mengambil data melalui API.

## Akun uji yang diprovisikan

| Peran | Email | Profil |
|---|---|---|
| OWNER | `owner@teatime.id` | Owner Tea Time |
| CASHIER | `kasir@teatime.id` | Kasir Tea Time |
| FINANCE | `finance@teatime.id` | Finance Tea Time |

Kata sandi tidak disimpan di repository. Ganti sebelum go-live. Database bisnis masih kosong; akun hanya memiliki profil, belum ada produk, bahan, akun kas, atau saldo awal.

## Startup dan kegagalan

- `AppConfig.live()` mengisi nilai publik default untuk define yang kosong, lalu `AppConfig.read()` memvalidasi URL, kunci, dan aturan HTTP lokal. Release memakai Render; debug memakai backend lokal.
- `lib/main.dart` melakukan health check `GET /health` sebelum session gate. Kegagalan koneksi menampilkan tombol **Coba lagi**.
- Request remote memakai timeout 90 detik dan koneksi 30 detik untuk cold start Render Free. Request mutasi tidak di-retry otomatis; checkout menyimpan intent dan mengirim ulang idempotency key yang sama.
- Konfigurasi yang ditimpa secara tidak valid menampilkan pesan `Konfigurasi layanan belum lengkap` dan petunjuk override.
- Error API dipetakan oleh `ApiError` menjadi pesan 400/401/403/404/409/422 atau kegagalan layanan.
- Tidak ada fallback ke data lokal. Empty state ditampilkan bila backend mengembalikan daftar kosong.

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

## Pengujian integrasi

### Otomatis terisolasi

`flutter test --no-pub test/backend_integration_test.dart` menjalankan router Express dan migration pada PostgreSQL embedded (PGlite) dengan JWT bertanda tangan acak. Pengujian mencakup tiga peran, penolakan akses, CRUD produk, checkout idempotent, resep/HPP, pembelian, pengeluaran, dan laporan. Tidak menyentuh database owner.

### Live opt-in

```powershell
$env:TEATIME_OWNER_EMAIL='owner@teatime.id'
$env:TEATIME_OWNER_PASSWORD='<rahasia>'
$env:TEATIME_CASHIER_EMAIL='kasir@teatime.id'
$env:TEATIME_CASHIER_PASSWORD='<rahasia>'
$env:TEATIME_FINANCE_EMAIL='finance@teatime.id'
$env:TEATIME_FINANCE_PASSWORD='<rahasia>'
flutter test test/live_backend_test.dart
```

Tes live memverifikasi login tiga peran, `/me`, empty state, empat laporan, CRUD produk dengan pembersihan, penolakan token tidak valid, pemetaan kegagalan koneksi, dan pencabutan refresh token saat logout. Kredensial hanya dibaca dari environment.

## Catatan backend live

- Migration `001`–`006` sudah diterapkan ke Supabase proyek `qgyvcxjckissmoyyqola`.
- Backend yang berjalan harus memakai verifier terbaru yang memilih JWKS untuk ES256/RS256/EdDSA dan HS256 untuk token legacy. Tanpa perbaikan ini, token Supabase ES256 ditolak dengan `401 UNAUTHENTICATED`.
- `GET /health` hanya memeriksa koneksi database. Pastikan migration sudah dijalankan sebelum menganggap backend siap.
