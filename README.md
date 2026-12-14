# KAIA Coffee

Bilingual coffee shop website for Medan. The website reads the latest menu and contact details from Supabase on page load. Customers order directly through WhatsApp or Grab. This site does not process payments or store customer orders.

- [Website](https://kaia-coffee.vercel.app)
- [Supabase Table Editor](https://supabase.com/dashboard/project/defpxggsofgxrnilnrvd/editor)
- [Vercel](https://vercel.com/nicholas-zen/kaia-coffee)

## Mengelola konten

Gunakan Table Editor di proyek **Kaia Coffee Project** milik Nicholas Zen Org. Setelah menyimpan perubahan, muat ulang situs untuk melihat hasilnya. Tidak perlu melakukan deploy ulang.

| Tabel | Cara memperbarui |
| --- | --- |
| `menu_items` | Atur nama, kategori, urutan (`position`), deskripsi dan harga dalam rupiah penuh. Contoh `17000` untuk Rp17.000. Kosongkan `large_price_idr` jika hanya ada satu ukuran. |
| `menu_categories` | Gunakan ID tetap, nama Inggris dan Indonesia, serta nomor urut. Kategori kosong tidak terlihat. |
| `cafe_profile` | Edit satu baris yang ada untuk alamat, jam buka harian WIB, WhatsApp dengan kode negara, nama Instagram tanpa @, tautan pendek Maps dan Grab. |

Produk dan kategori baru disimpan sebagai draf. Aktifkan `published` pada **keduanya** untuk menampilkan produk. Nonaktifkan `available` untuk menandai produk habis tanpa menghapusnya. Hanya simpan informasi publik di ketiga tabel ini.

Harga awal disalin dari dua foto menu di folder `assets` dalam satuan ribuan rupiah. Rasa yang memiliki harga sama dipisah, dan tambahan float dicatat sebagai entri tersendiri. Pudding Set mengikuti tulisan “Kosu Glory” pada foto.

Foto cetak dan kontak cadangan bersifat statis. Jika harga berubah, perbarui juga `assets/menu-1.webp` dan `assets/menu-2.webp` atau matikan `show_menu_photos` agar foto lama tidak ditampilkan saat katalog aktif. Saat API tidak terjangkau, pengunjung tetap bisa membuka foto dan kontak dari HTML. Perbarui salinan cadangan di repositori bila ada perubahan permanen.

## Development

Use Node.js 20.6+ and Python 3. Create a local `.env` containing the project URL and publishable key from Supabase.

```dotenv
SUPABASE_URL=https://defpxggsofgxrnilnrvd.supabase.co
SUPABASE_PUBLISHABLE_KEY=sb_publishable_REPLACE_ME
```

```sh
node --env-file=.env build.mjs
python -m http.server 8000 --bind 127.0.0.1 --directory dist
```

Open http://127.0.0.1:8000 and rebuild after source edits. Opening the source HTML directly shows the static fallback. Vercel uses the same two environment variables, runs `node build.mjs` and serves only `dist`. Both values are public browser configuration. Never use a service role or secret key.

## Database

The migrations in `supabase/migrations` are already applied on the linked project. For a new database, apply them in timestamp order. The first migration includes the initial menu. Do not replay the seed on an existing database.

The browser calls `GET /rest/v1/rpc/kaia_catalog` with the publishable key in the `apikey` header. The function runs with caller privileges. Anonymous and authenticated clients have read-only access subject to row level security. Run `supabase/tests/catalog.sql` in SQL Editor to check read access, draft filtering and a price update. The test rolls back its changes.
