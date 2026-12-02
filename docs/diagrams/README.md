# Diagram perancangan

Diagram masih merupakan rancangan Living Spaces, bukan bukti implementasi.

- `erd.png`: versi visual terakhir yang disetujui. SQLite hanya memiliki tabel `collections`; Firebase Authentication dan DummyJSON adalah sumber eksternal, bukan tabel lokal. Garis relasi merepresentasikan referensi logis, bukan foreign key SQLite.
- `use-case.*`: interaksi pengguna dengan fungsi utama aplikasi.
- `activity-diagram.*`: aktivitas pengguna dan sistem.
- `architecture.*`: arsitektur aplikasi.
- `user-flow.*`: navigasi enam halaman.

Sesuai PRD, skema fisik SQLite versi 1 menggunakan `id INTEGER PRIMARY KEY AUTOINCREMENT`, `user_id TEXT NOT NULL`, `product_id INTEGER NOT NULL`, `title TEXT NOT NULL`, `description TEXT NOT NULL`, `image_url TEXT NOT NULL`, dan `UNIQUE(user_id, product_id)`. Detail constraint ini tidak seluruhnya tertulis pada gambar ERD. Semua operasi koleksi dibatasi UID aktif.

File `.drawio` dan `.svg` tersedia untuk diagram selain ERD. ERD terakhir berupa raster PNG.
