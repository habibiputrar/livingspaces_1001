# Living Spaces

Katalog dan inspirasi dekorasi interior serta koleksi pribadi untuk proyek Aplikasi Mobile dan Praktikum Aplikasi Mobile, S1 Informatika Universitas Andalas.

- Nama launcher: Living Spaces 1001
- Proyek Flutter: `living_spaces_1001`
- Application ID: `dev.appmob.habibi.living_spaces_1001`
- API: https://dummyjson.com/products/category/home-decoration

## Status

Tahap perancangan. Aplikasi Flutter, autentikasi, pengujian, dan APK belum dibuat. Repository memuat aset asli, diagram, ringkasan kebutuhan, dan design system. Wireframe menunggu persetujuan sebelum mockup.

## Struktur

- `assets/branding/`: enam variasi logo asli dan ikon PNG.
- `assets/fonts/`: tempat font Inter lokal, belum disertakan.
- `docs/requirements/`: ringkasan kebutuhan.
- `docs/diagrams/`: ERD, use case, activity, architecture, dan user flow.
- `docs/design/`: design system, wireframe, mockup, dan prototype.
- `lib/`, `test/`: tempat implementasi dan pengujian berikutnya.

## Cakupan

Registrasi/login Firebase email-password, katalog REST API, detail dekorasi, koleksi SQLite per UID tanpa duplikasi, tema dengan SharedPreferences, dan logout. Dua ChangeNotifier: CollectionProvider dan ThemeProvider. Tidak ada transaksi atau fitur belanja.

## Dokumen dan integritas

Paket sumber hanya menyertakan ringkasan kebutuhan, bukan PDF ketentuan, PRD lengkap, atau modul praktikum 1–10. Kesesuaian dengan dokumen lengkap belum diverifikasi. Diagram dan logo dipertahankan dari paket sumber. ERD tersedia sebagai PNG saja.

Penataan repository dan wireframe dibantu ChatGPT/Codex. Commit mencerminkan pekerjaan aktual, tanpa pemalsuan tanggal. Target 15 commit dalam tiga minggu tidak dapat dipenuhi sekaligus melalui penataan ini.

Jangan commit password, keystore, key.properties, atau kredensial rahasia. Gunakan Firebase milik sendiri pada tahap implementasi.
