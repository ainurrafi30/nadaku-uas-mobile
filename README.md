# Nadaku (Pengembangan UAS)

Aplikasi pemutar preview lagu bergaya Spotify yang dibuat dengan **Flutter** dan **Dart**.
Seluruh data lagu, artis, dan album diambil secara dinamis dari **Deezer Public API**.

Repositori ini adalah **pengembangan lanjutan** dari proyek UTS Pemrograman Mobile (repositori UTS
terpisah dan tidak diubah). Pada UAS ditambahkan **fitur Playlist saya**, halaman **Artis serupa** (data dari API), dan **sistem navigasi**
berbasis named routes.

- Penulis: Ahmad Ainur Rafi (NIM 240605110020)
- Program Studi Teknik Informatika, Universitas Islam Negeri Maulana Malik Ibrahim Malang

## Yang ditambahkan, dikembangkan, dan di-improve pada UAS

| Jenis | Perubahan |
|---|---|
| **Ditambahkan** | UI **Playlist saya**: tab Playlist, halaman detail playlist, lembar "Tambah ke playlist", dialog buat/ubah nama/hapus playlist |
| **Ditambahkan** | Penyimpanan playlist di perangkat (`PlaylistsController` + SharedPreferences) |
| **Ditambahkan** | Halaman **Artis serupa** (`/related-artists`): mengambil data dari Deezer API (`/artist/{id}/related`) dengan `FutureBuilder` (loading, success, error), dibuka dari tombol "Artis serupa" di halaman detail artis |
| **Ditambahkan** | Halaman **Halaman tidak ditemukan** untuk rute yang tidak terdaftar |
| **Dikembangkan** | **Sistem navigasi**: tabel rute terpusat (named routes + `onGenerateRoute` + argumen bertipe), `onUnknownRoute`, transisi geser untuk pemutar, dan `NavigatorObserver` |
| **Dikembangkan** | Navigasi utama dari 3 menjadi **4 tab**, dengan penanganan tombol kembali (`PopScope`) |
| **Di-improve** | Setiap lagu punya **menu opsi (titik tiga)**: Tambah ke playlist, Lihat artis, Lihat album |
| **Di-improve** | Halaman Sedang diputar punya tombol Tambah ke playlist; geser untuk menghapus lagu dari playlist dengan tombol Urungkan |
| **Di-improve** | Izin `INTERNET` ditambahkan ke manifest utama Android sehingga build release dapat mengakses API |
| **Di-improve** | Pengujian otomatis bertambah dari 35 menjadi **53** kasus |

Tidak ada package baru yang ditambahkan.

## Sistem navigasi

Semua halaman didaftarkan di `lib/navigation/` dan dibuka dengan `Navigator.pushNamed`.

| Rute | Halaman | Argumen |
|---|---|---|
| `/` | `MainShell` (4 tab: Beranda, Cari, Favorit, Playlist) | - |
| `/player` | `PlayerScreen` (transisi geser dari bawah) | - |
| `/artist` | `ArtistScreen` | `ArtistArgs(id, name)` |
| `/album` | `AlbumScreen` | `AlbumArgs(id, title)` |
| `/playlist` | `PlaylistDetailScreen` | `PlaylistArgs(playlistId)` |
| `/related-artists` | `RelatedArtistsScreen` | `RelatedArtistsArgs(artistId, artistName)` |
| rute lain | `NotFoundScreen` (lewat `onUnknownRoute`) | - |

Rute yang tidak dikenal, atau rute yang dipanggil tanpa argumen yang sesuai, ditangani oleh
`NotFoundScreen`. Pada tab selain Beranda, tombol kembali membawa pengguna ke Beranda lebih dulu.

## Fitur utama

- **Beranda**: chart lagu, artis, dan album populer dunia, dengan filter genre.
- **Pencarian lagu** dengan jeda otomatis (debounce).
- **Pemutar preview 30 detik**: putar/jeda, geser posisi, sebelumnya/berikutnya, ulangi, dan pemutar mini.
- **Detail artis** dan **detail album**.
- **Artis serupa**: rekomendasi artis dari Deezer, dapat dibuka dari halaman detail artis.
- **Lagu favorit** dan **playlist** yang disimpan lokal di perangkat.
- **FutureBuilder** untuk kondisi *loading*, *success*, dan *error* (tombol "Coba lagi").

## Teknologi dan package

| Teknologi / package | Kegunaan |
|---|---|
| Flutter dan Dart 3 | Kerangka kerja dan bahasa pemrograman |
| `http` | Permintaan HTTP ke Deezer API |
| `just_audio` | Memutar audio preview |
| `shared_preferences` | Menyimpan favorit dan playlist |
| `cached_network_image` | Gambar jaringan dengan cache |
| `flutter_test` | Pengujian unit dan widget |

Sumber data: [Deezer API](https://developers.deezer.com/api) (tanpa API key untuk endpoint yang dipakai).

## Langkah menjalankan aplikasi

Prasyarat: [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart 3.9 atau lebih baru), perangkat Android atau emulator, dan koneksi internet.

```bash
git clone https://github.com/ainurrafi30/nadaku-uas-mobile.git
cd nadaku-uas-mobile
flutter pub get
flutter run
```

Catatan:

1. Jalankan di **Android atau iOS**. Versi web tidak didukung karena Deezer API tidak mengizinkan permintaan lintas-origin dari browser.
2. Izin internet (`android.permission.INTERNET`) sudah tercantum di `android/app/src/main/AndroidManifest.xml`, sehingga tidak perlu ditambahkan manual, baik untuk `flutter run` maupun `flutter build apk --release`.

3. Preview lagu hanya berdurasi 30 detik dan sebagian lagu tidak memiliki preview.

## Struktur folder

```
lib/
├── main.dart                  # titik masuk, konfigurasi rute MaterialApp
├── core/                      # konstanta, tema, formatter, util JSON, AppScope
├── models/                    # Track, Artist, Album, Genre, Playlist, data layar
├── navigation/                # [UAS] AppRoutes, AppRouter, AppNavigatorObserver
├── services/                  # DeezerService, pemutar, favorit, PlaylistsController
├── screens/                   # Beranda, Cari, Favorit, Playlist, detail playlist,
│                              # Pemutar, Artis, Artis serupa, Album, Halaman tidak ditemukan
└── widgets/                   # komponen yang dipakai ulang (+ dialog dan lembar playlist)
test/                          # pengujian unit dan widget (53 kasus)
```

## Pengujian

```bash
flutter analyze
flutter test
```

## Tangkapan layar

| Beranda | Detail artis | Artis serupa (baru) |
|---|---|---|
| ![Beranda](docs/screenshots/beranda.jpg) | ![Detail artis](docs/screenshots/artis.jpg) | ![Artis serupa](docs/screenshots/artis-serupa.jpg) |

| Tab Playlist (baru) | Detail playlist (baru) | Hapus lagu dengan geser (baru) |
|---|---|---|
| ![Tab Playlist](docs/screenshots/playlist.jpg) | ![Detail playlist](docs/screenshots/playlist-detail.jpg) | ![Hapus lagu](docs/screenshots/hapus-lagu.jpg) |
