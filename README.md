# GameFinder — Pengembangan UTS ke UAS

Aplikasi mobile berbasis **Flutter dan Dart** untuk menjelajahi katalog game gratis dari **FreeToGame API**. Versi UAS mempertahankan katalog dinamis, pencarian, filter, dan halaman detail dari UTS, lalu merapikan antarmuka menjadi tema gelap dengan tiga tab: **Beranda, Jelajahi, dan Favorit**. Data katalog dan detail diambil langsung dari server (bukan data statis di kode), sedangkan daftar favorit disimpan secara lokal memakai `shared_preferences`.

Pengembangan ini melanjutkan proyek UTS [`game-finder-uts`](https://github.com/SUCI-09/game-finder-uts): fungsi katalog, pencarian, dan detail dari UTS dipertahankan, lalu ditambahkan halaman/fitur baru pada UAS.

## Deskripsi Singkat

GameFinder membantu pengguna menemukan game gratis tanpa berpindah-pindah situs: pengguna mencari game, menyaring berdasarkan genre dan platform, membuka detail informasi game, dan menyimpan game favorit ke daftar pribadi di perangkat.

## Fitur Utama

- Katalog game dinamis dari FreeToGame API (gambar, judul, genre, platform, penerbit, dan deskripsi singkat).
- Beranda: sapaan, kolom pencarian, banner, kartu sorotan, pintasan genre, dan rekomendasi game.
- Pencarian berdasarkan judul, genre, developer, dan penerbit.
- Filter genre dan platform (Semua, HP/Mobile, PC/Laptop, Browser) serta pengurutan nama A–Z atau tanggal rilis.
- Halaman detail game: deskripsi, developer/penerbit, tanggal rilis, genre, platform, kebutuhan sistem, screenshot, dan tautan sumber.
- Tambah/hapus favorit; daftar favorit tersimpan lokal dan dapat dibuka dari navigasi bawah.
- Tampilan kondisi **loading, error dengan tombol coba lagi, data kosong, dan fallback gambar** saat gambar tidak tersedia.
- Tema gelap konsisten dengan navigasi bawah.

## Fitur Baru yang Ditambahkan pada UAS

1. **Navigasi tiga tab** (`lib/pages/app_shell.dart`): Beranda, Jelajahi, dan Favorit memakai `IndexedStack` dan bilah navigasi bawah, sehingga halaman baru terintegrasi dengan aplikasi UTS.
2. **Halaman Jelajahi** (`lib/pages/explore_page.dart`): pencarian, filter genre/platform, pengurutan, dan daftar hasil dari API; filter HP/Mobile menampilkan pesan informatif bila sumber tidak menyediakan data mobile.
3. **Halaman Detail** (`lib/pages/detail_page.dart`): data detail dari endpoint API, kebutuhan sistem, screenshot, serta tautan resmi yang dibuka melalui `url_launcher`.
4. **Halaman Favorit** (`lib/pages/favorites_page.dart` + `lib/services/favorite_store.dart`): tombol hati untuk tambah/hapus favorit; data disimpan sebagai JSON lokal dengan `shared_preferences` dan bertahan antar-sesi.
5. **Penanganan asynchronous** (`lib/services/game_api.dart`): permintaan HTTP dengan batas waktu 20 detik, pemeriksaan status respons, konversi JSON ke model Dart (`lib/model/game.dart`), dan state Loading/Success/Error melalui `FutureBuilder`.

## Teknologi dan Package

| Package | Fungsi |
|---|---|
| Flutter & Dart | Kerangka kerja dan bahasa utama aplikasi |
| `http` | Mengirim permintaan HTTP ke FreeToGame API dan menerima respons |
| `shared_preferences` | Menyimpan daftar game favorit secara lokal di perangkat |
| `url_launcher` | Membuka tautan sumber game melalui browser bawaan perangkat |
| `flutter_test`, `flutter_lints` | Pengujian widget dan aturan analisis kode |

## Langkah Menjalankan Aplikasi

Prasyarat: Flutter SDK terinstal dan perangkat/emulator dalam kondisi jalan. Dari folder yang berisi `pubspec.yaml`:

```sh
flutter pub get
flutter run
```

Aplikasi membutuhkan koneksi internet untuk mengambil katalog dan detail game dari FreeToGame API.

## Sumber Data (API)

- Daftar game: `https://www.freetogame.com/api/games`
- Detail game: `https://www.freetogame.com/api/game?id=ID_GAME`
- Dokumentasi: `https://www.freetogame.com/api-doc`

## Struktur Proyek Penting

- `lib/main.dart` — titik masuk aplikasi dan route halaman detail.
- `lib/pages/app_shell.dart` — navigasi tiga tab utama.
- `lib/pages/home_page.dart` — Beranda, sorotan, dan pintasan genre.
- `lib/pages/explore_page.dart` — pencarian, filter, dan urutan katalog.
- `lib/pages/detail_page.dart` — detail game dari API.
- `lib/pages/favorites_page.dart` — daftar favorit dan tombol hapus.
- `lib/services/game_api.dart` — klien API FreeToGame (request, status, parsing JSON).
- `lib/services/favorite_store.dart` — penyimpanan favorit lokal.
- `lib/model/game.dart` — model Dart hasil konversi JSON.
- `lib/widgets/` — tema, tombol favorit, dan komponen bersama.
- `test/widget_test.dart` — pengujian widget dasar.

## Catatan Platform

FreeToGame API yang digunakan menyajikan kategori **PC dan browser**. Filter HP/Mobile disediakan sebagai penyaring; bila respons API tidak memuat data mobile, aplikasi menampilkan keadaan kosong beserta penjelasan, dan tidak menambahkan klaim tautan toko mobile yang tidak tersedia dari sumber data.

## Tautan Repositori
- UTS (basis pengembangan): `https://github.com/SUCI-09/game-finder-uts`
