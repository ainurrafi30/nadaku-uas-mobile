import '../core/json_utils.dart';
import 'track.dart';

/// Playlist buatan pengguna: nama dan daftar lagu yang disimpan di perangkat.
class Playlist {
  const Playlist({
    required this.id,
    required this.name,
    this.tracks = const <Track>[],
  });

  final String id;
  final String name;
  final List<Track> tracks;

  int get trackCount => tracks.length;

  /// Sampul playlist mengikuti sampul lagu pertama (kosong jika belum ada lagu).
  String get coverUrl => tracks.isEmpty ? '' : tracks.first.album.coverMedium;

  bool contains(int trackId) => tracks.any((track) => track.id == trackId);

  Playlist copyWith({String? name, List<Track>? tracks}) {
    return Playlist(
      id: id,
      name: name ?? this.name,
      tracks: tracks ?? this.tracks,
    );
  }

  factory Playlist.fromJson(Map<String, dynamic> json) {
    return Playlist(
      id: asString(json['id']),
      name: asString(json['name'], fallback: 'Playlist'),
      tracks: asMapList(json['tracks'])
          .map((item) => Track.fromJson(item))
          .where((track) => track.id != 0)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'tracks': tracks.map((track) => track.toJson()).toList(),
    };
  }
}
