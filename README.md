# GameFinder — Pengembangan UTS ke UAS

Aplikasi Flutter untuk menjelajahi katalog game gratis dari FreeToGame API. Versi ini merapikan antarmuka menjadi tema gelap dengan tiga tab: Beranda, Jelajahi, dan Favorit. Data katalog dan detail tetap menggunakan API proyek sebelumnya; game favorit tetap disimpan secara lokal memakai `shared_preferences`.

## Fitur
- Katalog game dinamis dari FreeToGame.
- Pencarian judul, genre, developer, dan publisher.
- Filter genre dan platform (HP/Mobile, PC/Laptop, atau Browser), serta pengurutan berdasarkan tanggal rilis atau nama. Filter HP/Mobile menampilkan pesan informatif bila API tidak mengirim data mobile.
- Halaman detail berisi deskripsi, developer/publisher, kebutuhan sistem, screenshot, dan tautan resmi jika tersedia.
- Tambah/hapus favorit dan simpan lokal di perangkat.
- Tampilan loading, error, coba lagi, data kosong, dan fallback gambar.
- Tema gelap dan navigasi bawah.

## Teknologi
- Flutter dan Dart
- `http` untuk request API
- `shared_preferences` untuk penyimpanan favorit lokal
- `url_launcher` untuk membuka tautan resmi

## Menjalankan aplikasi
Dari folder yang berisi `pubspec.yaml`:

```sh
flutter pub get
flutter run
```

Perangkat membutuhkan koneksi internet untuk mengambil katalog/detail game.

## API dan sumber data
- Daftar game: `https://www.freetogame.com/api/games`
- Detail game: `https://www.freetogame.com/api/game?id=ID_GAME`
- Dokumentasi: `https://www.freetogame.com/api-doc`

## Struktur penting
- `lib/pages/app_shell.dart`: navigasi tab aplikasi.
- `lib/pages/home_page.dart`: beranda dan sorotan game.
- `lib/pages/explore_page.dart`: pencarian, filter, dan urutan.
- `lib/pages/detail_page.dart`: detail dari API.
- `lib/pages/favorites_page.dart`: daftar dan penghapusan favorit.
- `lib/services/game_api.dart`: client API FreeToGame.
- `lib/services/favorite_store.dart`: penyimpanan favorit lokal.
- `lib/widgets/game_finder_theme.dart`: palet warna dan tema UI.

FreeToGame saat ini mendokumentasikan platform `pc`, `browser`, dan `all`; opsi HP/Mobile hanya menampilkan game bila respons API benar-benar mengandung platform mobile. Jika tidak, aplikasi menjelaskan bahwa katalog sumber belum menyediakan data tersebut. Tautan game memakai URL yang dikirim FreeToGame dan tidak diklaim sebagai tautan toko/website resmi mobile.

Proyek ini merupakan salinan pengembangan UAS. Folder proyek UTS asal tidak diubah oleh redesign ini.
