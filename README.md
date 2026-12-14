# Living Spaces

Aplikasi katalog dan inspirasi dekorasi interior untuk proyek akhir mata kuliah Aplikasi Mobile dan Praktikum Aplikasi Mobile.

**Habibi Putra Rizqullah**

NIM 2411531001

## Fitur

- Registrasi, login, dan pemulihan sesi dengan Firebase Authentication.
- Katalog DummyJSON, detail dekorasi, dan transisi Hero.
- Koleksi lokal SQLite per akun, dengan tombol simpan/hapus dan gestur geser ke kiri.
- Tema terang dan gelap yang tersimpan, serta logout.
- Pencarian dekorasi dan furnitur, jumlah hasil, serta pilihan grid/list yang tersimpan.
- Tambah, ubah, dan hapus item katalog melalui simulasi API.
- Informasi akun, jumlah koleksi, dan hapus seluruh koleksi akun aktif dengan konfirmasi.
- Catatan koleksi, penghitung penggunaan dekorasi, dan urutan terbaru/nama yang tersimpan. SQLite versi 2 memigrasikan koleksi lama tanpa menghapusnya.

Nama proyek Flutter adalah `living_spaces_1001`. Nama launcher **Living Spaces** dan application ID Android `dev.appmob.habibi.living_spaces_1001`.

## Menjalankan di Android

Siapkan Flutter 3.47 atau yang kompatibel dengan Dart 3.13, lalu jalankan `flutter pub get`.

1. Daftarkan aplikasi Android dengan application ID di atas pada proyek Firebase milikmu. Aktifkan **Authentication → Sign-in method → Email/Password**.
2. Ambil nilai konfigurasi client dari `google-services.json` untuk aplikasi Android tersebut. Buat `firebase.local.json` di root proyek dengan pemetaan di bawah.
3. Jalankan `flutter run --dart-define-from-file=firebase.local.json`.

| Kunci di `firebase.local.json` | Sumber di `google-services.json` |
|---|---|
| `FIREBASE_API_KEY` | `client[].api_key[].current_key` |
| `FIREBASE_APP_ID` | `client[].client_info.mobilesdk_app_id` |
| `FIREBASE_MESSAGING_SENDER_ID` | `project_info.project_number` |
| `FIREBASE_PROJECT_ID` | `project_info.project_id` |

Gunakan objek `client[]` yang nama paketnya cocok dan simpan semua nilai sebagai string JSON. Tanpa konfigurasi, aplikasi membuka form dengan pesan setup dan tombol autentikasi dinonaktifkan. Konfigurasi ini berisi identitas client. Simpan kredensial server, service-account JSON, dan kunci penandatanganan di luar repositori.

Untuk uji lokal, jalankan `firebase emulators:start --only auth --project demo-living-spaces` dengan Firebase CLI. Buka Android Emulator, lalu jalankan `flutter run --dart-define=USE_FIREBASE_AUTH_EMULATOR=true` dari terminal lain. Gunakan akun uji. Opsi tersebut berlaku pada build debug.

## Pengujian dan build

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --debug --dart-define-from-file=firebase.local.json
```

Untuk APK release yang bisa dipasang, gunakan keystore milikmu. Buat `android/key.properties` berisi `storeFile`, `storePassword`, `keyAlias`, dan `keyPassword`. Isi `storeFile` dengan path absolut ke keystore atau path relatif terhadap folder `android/`. Jalankan `flutter build apk --release --dart-define-from-file=firebase.local.json`. Tanpa konfigurasi keystore, build release menghasilkan APK tanpa tanda tangan.

## Struktur

- `lib/screens/` memuat layar dan navigasi.
- `lib/models/`, `lib/services/`, dan `lib/providers/` memuat model, akses data, dan state aplikasi.
- `assets/` memuat logo serta font Inter.
- `docs/` memuat ringkasan kebutuhan, diagram, dan rancangan.
- `test/` memuat unit test dan widget test.

Perluasan fitur mengikuti permintaan pengguna setelah implementasi awal. Katalog menggabungkan kategori `home-decoration`, `furniture`, dan `kitchen-accessories`. Pencarian menyaring nama dan deskripsi dari ketiga kategori. DummyJSON menyimulasikan POST/PUT/DELETE, sehingga perubahan katalog berlaku selama sesi halaman dan kembali ke data server saat aplikasi dimulai ulang. Item tambahan memakai ID lokal unik agar respons ID simulasi berulang tidak menimpa item lain. Koleksi yang disimpan ke SQLite tetap persisten.

Endpoint katalog awal adalah `https://dummyjson.com/products/category/home-decoration`. Katalog dan gambar membutuhkan koneksi internet. Koleksi dan tema tersimpan di perangkat.

## Penggunaan AI

ChatGPT/Codex digunakan untuk membantu penataan repositori, rancangan awal, implementasi Flutter, dan pengujian. Kode serta hasil pengujian perlu dipahami untuk demonstrasi dan ujian.
