# Living Spaces — Ringkasan kebutuhan

Status: rancangan berdasarkan PRD, belum diimplementasikan.

Aplikasi Android Flutter/Dart untuk melihat katalog dekorasi interior dan menyimpan koleksi pribadi. Bukan aplikasi belanja.

## Fungsional

| ID | Kebutuhan |
|---|---|
| F01 | Registrasi Firebase email/password, konfirmasi password, validasi dan pesan error. |
| F02 | Login Firebase email/password, loading, pencegahan submit ganda, authStateChanges dan pemulihan sesi. |
| F03 | Katalog dari REST API, grid dua kolom, loading/data/kosong/error dan Coba lagi. |
| F04 | Detail gambar, nama dan deskripsi, passing Product melalui constructor, tombol simpan/hapus. |
| F05 | Simpan koleksi SQLite per UID tanpa duplikasi; status berubah setelah operasi berhasil. |
| F06 | Tampilkan koleksi akun aktif; buka detail; swipe-to-delete tanpa mengubah API. |
| F07 | Tema terang/gelap, tersimpan dengan shared_preferences (is_dark). |
| F08 | Logout Firebase, bersihkan state koleksi, lindungi halaman autentikasi. |

## Batasan dan kebutuhan teknis

Enam halaman: Login, Registrasi, Katalog, Detail, Koleksi, Pengaturan. Navigasi bawah: Katalog, Koleksi, Pengaturan. Tidak ada pencarian, filter, transaksi, AR, AI, Firestore, sinkronisasi, paginasi atau cache katalog offline.

Endpoint: `GET https://dummyjson.com/products/category/home-decoration`. Model Product menggunakan id, title, description, thumbnail. HTTP di service terpisah, status code, timeout dan fromJson. Gunakan GridView.builder dan Image.network dengan loadingBuilder/errorBuilder. Logo lokal, font Inter lokal. CollectionProvider dan ThemeProvider menggunakan ChangeNotifier. SQLite versi 1, collections, UNIQUE(user_id, product_id). Jangan mencampur data antar akun; jangan simpan password di SQLite/preferences. Hero, AnimatedSwitcher dan swipe-to-delete.

Minimal 3 test (unit parsing, unit koleksi dengan fake, widget error/retry), tanpa jaringan asli; flutter analyze tanpa error. APK release ditandatangani sendiri, izin INTERNET pada manifest utama, nama dan ikon sendiri, berjalan tanpa flutter run. Nama launcher Living Spaces 1001. Nama proyek sesuai PRD: living_spaces_1001. Application ID: dev.appmob.habibi.living_spaces_1001. Nama repository boleh berbeda dari nama proyek. Minimal 15 commit dalam 3 minggu berbeda sesuai dokumen tugas; jangan memalsukan waktu commit. Jangan commit keystore, key.properties atau API key. Catat penggunaan AI secara jujur.

Rancangan visual: Glacier Blue, Inter, enam halaman, tanpa dekorasi visual berlebihan. Lihat design system.
