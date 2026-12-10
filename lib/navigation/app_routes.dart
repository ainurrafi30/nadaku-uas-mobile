/// Nama-nama rute aplikasi. Seluruh perpindahan halaman memakai konstanta ini
/// sehingga tidak ada nama rute yang ditulis manual (rawan salah ketik).
class AppRoutes {
  const AppRoutes._();

  static const String home = '/';
  static const String player = '/player';
  static const String artist = '/artist';
  static const String album = '/album';
  static const String playlist = '/playlist';
}

/// Argumen bertipe untuk rute [AppRoutes.artist].
class ArtistArgs {
  const ArtistArgs({required this.id, this.name});

  final int id;
  final String? name;
}

/// Argumen bertipe untuk rute [AppRoutes.album].
class AlbumArgs {
  const AlbumArgs({required this.id, this.title});

  final int id;
  final String? title;
}

/// Argumen bertipe untuk rute [AppRoutes.playlist].
class PlaylistArgs {
  const PlaylistArgs({required this.playlistId});

  final String playlistId;
}
