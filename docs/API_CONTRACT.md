# Kontrak integrasi frontend

Acuan implementasi adalah PRD frontend 1.0 bagian 20. Revisi OpenAPI backend belum tersedia untuk diverifikasi. Nama properti dan izin di bawah merupakan pemetaan yang digunakan klien. Cocokkan terhadap OpenAPI staging sebelum mengaktifkan transaksi nyata.

| Alur | Request dan data yang digunakan |
|---|---|
| Sesi | Supabase Auth memberikan token. GET /me memberikan id, name, role, permissions, dan kebijakan checkout yang dapat dibaca kasir. |
| Katalog | GET /products menerima page, limit, q atau status. Produk memuat id, name, selling_price, sku, is_active, track_stock, available_stock. GET detail, POST, PATCH dan DELETE menggunakan resource products. |
| Pembayaran | POST /sales/checkout menerima Idempotency-Key, items dengan product_id dan qty, ktm, expected_total, payment_method serta amount_received atau payment_confirmed. Respons harus memberikan id dan status POSTED. |
| Nota dan void | GET /sales dan /sales/{id} memberikan snapshot invoice, items, subtotal, discount_total, net_total, payment_method dan status. POST /sales/{id}/void membutuhkan reason. |
| Bahan dan HPP | CRUD /ingredients. GET dan POST /products/{id}/recipes mengakses versi dan draf. POST /recipes/{id}/calculate mengembalikan unit_cost dan can_approve. POST /recipes/{id}/approve menerima versi bila tersedia. |
| Keuangan | CRUD draf /expenses. GET /dashboard dan /reports/sales menerima from dan to inklusif. UI membaca summary, trend, top_products dan payment_methods. |
| Operasi | Daftar baca dari /inventory, /inventory/movements, /purchases, /production, /capital, /members dan /cash/movements. |
| Pengaturan | GET /settings untuk owner yang memiliki settings.read. |

Semua path relatif terhadap API_BASE_URL. Respons sukses dibungkus data, dengan 204 untuk operasi tanpa body. Error JSON menggunakan error.code. Aturan stok, harga, HPP, reversal, hak akses dan deduplikasi checkout merupakan tanggung jawab server. Endpoint daftar harus memfilter data kasir di server.

Profil mengembalikan daftar izin eksplisit seperti products.read, products.write, sales.checkout, sales.read, sales.void, ingredients.read, recipes.write, expenses.read dan reports.sales. Fitur opsional menggunakan daftar features. Profil kasir dapat memuat checkout.payment_methods dan checkout.ktm_discount_per_unit. Selama skema ini belum dikonfirmasi, input operasional yang belum disediakan tetap dinonaktifkan.

Verifikasi staging harus mencakup replay kunci yang sama setelah timeout, 401, 403, konflik harga/stok, pembatasan detail nota per kasir, snapshot HPP, serta tanggal bisnis Asia/Jakarta.
