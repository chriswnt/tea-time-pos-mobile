# Audit visual Tea Time POS

Acuan desain adalah lima board yang disediakan di docs/design-references. Kedua salinan PRD mencakup 50 layar, batas hak akses server, snapshot nota dan retry checkout. Ukuran kolase berbeda antarboard. Pengukuran perangkat menggunakan dp.

| Board | Struktur acuan | Kondisi awal |
| --- | --- | --- |
| Beranda | Wordmark serif, sapaan, periode, kartu omzet cokelat, dua metrik, CTA kuning dan empat pintasan | Metrik berupa ListTile, login dan bootstrap terpisah, demo langsung membuka shell |
| Kasir | Pencarian, tab kategori, baris botol/harga, kontrol tambah, ringkasan bawah, metode bayar dan nota | List teks tanpa thumbnail, checkout dan metode digabung, demo belum mendukung transaksi |
| Produk | Daftar kompak, formulir berlabel, bahan, resep per bahan, HPP per botol, stok dan batch | Editor generik dan modul operasional tersebar di menu lainnya |
| Keuangan | Kartu saldo, jumlah masuk/keluar dan akses ke ledger per periode | Halaman utama berupa daftar link |
| Lainnya | Daftar ikon dan chevron, profil dengan avatar, pengaturan dan utilitas | Profil dan aksi operasional bercampur |

Pertahankan Provider keranjang, REST, Supabase Auth, cek izin, versi resep dan intent pembayaran. Nilai pada board hanya contoh. Screenshot pembanding diambil dari emulator dengan data sintetis.
