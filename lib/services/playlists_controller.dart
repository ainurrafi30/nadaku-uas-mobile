import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/playlist.dart';
import '../models/track.dart';

/// Mengelola playlist pengguna (buat, ubah nama, hapus, tambah/hapus lagu).
///
/// Data disimpan di SharedPreferences sehingga tetap ada setelah aplikasi
/// ditutup. Setiap perubahan langsung memberi tahu widget yang mendengarkan.
class PlaylistsController extends ChangeNotifier {
  PlaylistsController(this._prefs) {
    _restore();
  }

  static const String _storageKey = 'nadaku.playlists.v1';
  static const String defaultName = 'Playlist baru';
  static const int maxNameLength = 40;

  final SharedPreferences _prefs;
  final List<Playlist> _items = <Playlist>[];

  /// Daftar playlist, yang terbaru di urutan teratas.
  List<Playlist> get items => List<Playlist>.unmodifiable(_items);
  int get count => _items.length;

  Playlist? byId(String id) {
    for (final playlist in _items) {
      if (playlist.id == id) return playlist;
    }
    return null;
  }

  bool containsTrack(String playlistId, int trackId) {
    return byId(playlistId)?.contains(trackId) ?? false;
  }

  Playlist create(String name) {
    final playlist = Playlist(id: _newId(), name: _cleanName(name));
    _items.insert(0, playlist);
    _commit();
    return playlist;
  }

  void rename(String id, String name) {
    _replace(id, (playlist) => playlist.copyWith(name: _cleanName(name)));
  }

  void delete(String id) {
    _items.removeWhere((playlist) => playlist.id == id);
    _commit();
  }

  /// Menambah lagu ke playlist. Mengembalikan false bila playlist tidak ada
  /// atau lagu tersebut sudah berada di dalamnya.
  bool addTrack(String id, Track track, {int? index}) {
    final playlist = byId(id);
    if (playlist == null || playlist.contains(track.id)) return false;

    final tracks = List<Track>.of(playlist.tracks);
    final position = (index ?? tracks.length).clamp(0, tracks.length).toInt();
    tracks.insert(position, track);
    _replace(id, (current) => current.copyWith(tracks: tracks));
    return true;
  }

  void removeTrack(String id, int trackId) {
    _replace(
      id,
      (playlist) => playlist.copyWith(
        tracks:
            playlist.tracks.where((track) => track.id != trackId).toList(),
      ),
    );
  }

  // ---------------------------------------------------------------------------

  String _cleanName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return defaultName;
    return trimmed.length > maxNameLength
        ? trimmed.substring(0, maxNameLength)
        : trimmed;
  }

  String _newId() {
    var value = DateTime.now().microsecondsSinceEpoch;
    while (_items.any((playlist) => playlist.id == '$value')) {
      value++;
    }
    return '$value';
  }

  void _replace(String id, Playlist Function(Playlist playlist) change) {
    final index = _items.indexWhere((playlist) => playlist.id == id);
    if (index < 0) return;
    _items[index] = change(_items[index]);
    _commit();
  }

  void _commit() {
    notifyListeners();
    unawaited(_persist());
  }

  Future<void> _persist() async {
    final encoded = _items.map((item) => jsonEncode(item.toJson())).toList();
    await _prefs.setStringList(_storageKey, encoded);
  }

  void _restore() {
    final raw = _prefs.getStringList(_storageKey) ?? const <String>[];
    for (final entry in raw) {
      try {
        final decoded = jsonDecode(entry);
        if (decoded is Map) {
          final playlist = Playlist.fromJson(Map<String, dynamic>.from(decoded));
          if (playlist.id.isNotEmpty) _items.add(playlist);
        }
      } catch (_) {
        // Data yang rusak dilewati agar aplikasi tetap bisa dibuka.
      }
    }
  }
}
