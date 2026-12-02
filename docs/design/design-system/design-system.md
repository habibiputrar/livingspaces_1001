# Living Spaces — Design System v1.0

Status: rancangan, belum diimplementasikan. Android / Flutter. Referensi frame 390 × 844 dp.

## Identitas
Gunakan logo asli dari aset branding. Logo horizontal pada katalog, logo vertikal pada autentikasi, ikon aplikasi untuk launcher. Logo inverse memiliki latar navy bawaan; jangan menimpa bentuk atau warnanya.

## Warna
| Token | Light | Dark |
|---|---|---|
| background | #F5F7FA | #0B1425 |
| surface | #FFFFFF | #14233A |
| onSurface | #0A1F44 | #F4F8FC |
| secondaryText | #52647B | #B7C7DB |
| primary | #0D3E7C | #B9DEFF |
| onPrimary | #FFFFFF | #0A1F44 |
| accent | #1579E6 | #5BAFF9 |
| selectedText | #0D3E7C | #5BAFF9 |
| selectedSurface | #EAF6FF | #203B5A |
| outline | #C3CEDB | #41536C |
| error | #B42318 | #FDA29B |

Palet merek asli: #0A1F44, #0D3E7C, #1579E6, #5BAFF9, #B9DEFF, #EAF6FF, #FFFFFF. Warna netral dan error adalah tambahan untuk kebutuhan antarmuka. Gunakan warna selectedText, bukan aksen biru terang, untuk label aktif pada latar putih.

## Tipografi
Inter, aset lokal. Ukuran dalam sp; line height dalam sp.
| Peran | Ukuran / line height | Bobot |
|---|---|---|
| Judul halaman | 28 / 36 | 700 |
| Subjudul | 20 / 28 | 600 |
| Nama dekorasi | 16 / 24 | 500 |
| Isi / form | 14 / 20 | 400 |
| Label kecil | 12 / 16 | 400 |

## Layout
- Margin horizontal 20 dp, jarak grid 12 dp, dua kolom; kartu mengikuti ruang tersedia.
- Spacing 4, 8, 12, 16, 20, 24, 32 dp.
- Radius 8 dp untuk foto, 10 dp untuk input/tombol, 12 dp untuk kartu, 16 dp untuk panel bila perlu.
- Target sentuh minimal 48 × 48 dp; ikon outline 24 dp. Gunakan SafeArea dan layout yang dapat digulir.

## Komponen dan perilaku
- Tombol utama: isi solid; saat proses tampilkan loading dan nonaktifkan aksi berulang. Tombol hapus dari koleksi menggunakan outline.
- Input: label tetap terlihat, error inline; password bisa ditampilkan/disembunyikan.
- Katalog: grid gambar dominan dan judul saja; gambar dalam papan design system adalah placeholder, bukan produk API.
- Koleksi: list thumbnail dan judul, swipe untuk menghapus dengan confirmDismiss jika operasi database berhasil.
- Navigasi: Katalog, Koleksi, Pengaturan. Detail dan autentikasi tanpa navigasi bawah.
- Tema: switch terang/gelap, simpan is_dark melalui shared_preferences.
- State: loading, data, kosong, error + Coba lagi; loadingBuilder dan errorBuilder untuk gambar. Pesan simpan/hapus gagal tidak boleh menyatakan sukses.
- Hero gambar, AnimatedSwitcher tombol simpan/hapus, swipe-to-delete. Tidak ada animasi dekoratif tambahan.

Tidak menambah fitur di luar PRD. Papan SVG memiliki teks dan bentuk yang dapat diedit; logo adalah raster asli yang disematkan. Tidak berisi Auto Layout atau prototype Figma. Font Inter perlu dipasang atau ditambahkan ke proyek secara terpisah.
