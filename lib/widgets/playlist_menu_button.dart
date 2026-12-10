import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/playlist.dart';
import 'playlist_dialogs.dart';

enum _PlaylistAction { rename, delete }

/// Menu titik tiga untuk satu playlist: ubah nama atau hapus.
class PlaylistMenuButton extends StatelessWidget {
  const PlaylistMenuButton({super.key, required this.playlist, this.onDeleted});

  final Playlist playlist;

  /// Dipanggil setelah playlist benar-benar terhapus (misalnya untuk menutup halaman).
  final VoidCallback? onDeleted;

  Future<void> _handle(BuildContext context, _PlaylistAction action) async {
    if (action == _PlaylistAction.rename) {
      await promptRenamePlaylist(context, playlist);
    } else {
      final deleted = await promptDeletePlaylist(context, playlist);
      if (deleted) onDeleted?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_PlaylistAction>(
      tooltip: 'Opsi playlist',
      color: AppColors.surfaceHigh,
      icon: const Icon(Icons.more_vert_rounded),
      onSelected: (action) => _handle(context, action),
      itemBuilder: (context) => const <PopupMenuEntry<_PlaylistAction>>[
        PopupMenuItem<_PlaylistAction>(
          value: _PlaylistAction.rename,
          child: Text('Ubah nama'),
        ),
        PopupMenuItem<_PlaylistAction>(
          value: _PlaylistAction.delete,
          child: Text('Hapus playlist'),
        ),
      ],
    );
  }
}
