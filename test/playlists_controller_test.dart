import 'package:flutter_test/flutter_test.dart';
import 'package:nadaku/models/album.dart';
import 'package:nadaku/models/artist.dart';
import 'package:nadaku/models/track.dart';
import 'package:nadaku/services/playlists_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

Track _track(int id) {
  return Track(
    id: id,
    title: 'Lagu $id',
    durationSeconds: 200,
    previewUrl: 'https://example.com/$id.mp3',
    artist: const Artist(id: 1, name: 'Artis'),
    album: const Album(id: 1, title: 'Album'),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<SharedPreferences> freshPrefs() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    return SharedPreferences.getInstance();
  }

  test('create menambah playlist baru di urutan teratas', () async {
    final controller = PlaylistsController(await freshPrefs());

    final first = controller.create('Santai');
    final second = controller.create('Olahraga');

    expect(controller.count, 2);
    expect(controller.items.first.id, second.id);
    expect(controller.items.last.name, 'Santai');
    expect(first.id, isNot(second.id));
  });

  test('nama kosong diganti nama bawaan dan nama panjang dipotong', () async {
    final controller = PlaylistsController(await freshPrefs());

    final empty = controller.create('   ');
    final long = controller.create('a' * 60);

    expect(empty.name, PlaylistsController.defaultName);
    expect(long.name.length, PlaylistsController.maxNameLength);
  });

  test('rename mengubah nama playlist', () async {
    final controller = PlaylistsController(await freshPrefs());
    final playlist = controller.create('Lama');

    controller.rename(playlist.id, 'Baru');

    expect(controller.byId(playlist.id)?.name, 'Baru');
  });

  test('addTrack menambah lagu dan menolak lagu yang sama', () async {
    final controller = PlaylistsController(await freshPrefs());
    final playlist = controller.create('Santai');

    expect(controller.addTrack(playlist.id, _track(1)), isTrue);
    expect(controller.addTrack(playlist.id, _track(1)), isFalse);
    expect(controller.addTrack('tidak-ada', _track(2)), isFalse);

    expect(controller.byId(playlist.id)?.trackCount, 1);
    expect(controller.containsTrack(playlist.id, 1), isTrue);
    expect(controller.containsTrack(playlist.id, 2), isFalse);
  });

  test('addTrack dengan index menyisipkan lagu pada posisi tertentu', () async {
    final controller = PlaylistsController(await freshPrefs());
    final playlist = controller.create('Santai');
    controller.addTrack(playlist.id, _track(1));
    controller.addTrack(playlist.id, _track(2));

    controller.addTrack(playlist.id, _track(3), index: 0);

    final ids = controller.byId(playlist.id)!.tracks.map((t) => t.id).toList();
    expect(ids, <int>[3, 1, 2]);
  });

  test('removeTrack menghapus lagu dari playlist', () async {
    final controller = PlaylistsController(await freshPrefs());
    final playlist = controller.create('Santai');
    controller.addTrack(playlist.id, _track(1));
    controller.addTrack(playlist.id, _track(2));

    controller.removeTrack(playlist.id, 1);

    final ids = controller.byId(playlist.id)!.tracks.map((t) => t.id).toList();
    expect(ids, <int>[2]);
  });

  test('delete menghapus playlist', () async {
    final controller = PlaylistsController(await freshPrefs());
    final playlist = controller.create('Santai');

    controller.delete(playlist.id);

    expect(controller.count, 0);
    expect(controller.byId(playlist.id), isNull);
  });

  test('playlist dan isinya tetap tersimpan setelah dibuat ulang', () async {
    final prefs = await freshPrefs();
    final first = PlaylistsController(prefs);
    final playlist = first.create('Santai');
    first.addTrack(playlist.id, _track(1));
    first.addTrack(playlist.id, _track(2));
    await pumpEventQueue();

    final second = PlaylistsController(prefs);

    expect(second.count, 1);
    expect(second.items.single.name, 'Santai');
    expect(second.items.single.tracks.map((t) => t.id).toList(), <int>[1, 2]);
  });
}
