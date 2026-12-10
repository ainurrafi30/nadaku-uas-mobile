import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/theme.dart';
import '../models/playlist.dart';
import '../models/track.dart';
import '../services/playlists_controller.dart';
import 'cover_image.dart';
import 'playlist_dialogs.dart';

/// Menampilkan lembar bawah "Tambah ke playlist" untuk sebuah lagu.
Future<void> showAddToPlaylistSheet(BuildContext context, Track track) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    builder: (sheetContext) => _AddToPlaylistSheet(track: track),
  );
}

class _AddToPlaylistSheet extends StatelessWidget {
  const _AddToPlaylistSheet({required this.track});

  final Track track;

  Future<void> _createAndAdd(
    BuildContext context,
    PlaylistsController playlists,
  ) async {
    final created = await promptCreatePlaylist(context);
    if (created == null) return;
    playlists.addTrack(created.id, track);
  }

  void _toggle(PlaylistsController playlists, Playlist playlist) {
    if (playlist.contains(track.id)) {
      playlists.removeTrack(playlist.id, track.id);
    } else {
      playlists.addTrack(playlist.id, track);
    }
  }

  @override
  Widget build(BuildContext context) {
    final playlists = AppScope.of(context).playlists;
    final maxHeight = MediaQuery.of(context).size.height * 0.6;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: ListenableBuilder(
          listenable: playlists,
          builder: (context, _) {
            return ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: 16),
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    'Tambah ke playlist',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                ),
                ListTile(
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceHigh,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.add_rounded, color: AppColors.accent),
                  ),
                  title: const Text(
                    'Playlist baru',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  onTap: () => _createAndAdd(context, playlists),
                ),
                for (final playlist in playlists.items)
                  _PlaylistChoice(
                    key: ValueKey<String>(playlist.id),
                    playlist: playlist,
                    trackId: track.id,
                    onToggle: () => _toggle(playlists, playlist),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PlaylistChoice extends StatelessWidget {
  const _PlaylistChoice({
    super.key,
    required this.playlist,
    required this.trackId,
    required this.onToggle,
  });

  final Playlist playlist;
  final int trackId;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final added = playlist.contains(trackId);

    return ListTile(
      leading: CoverImage(
        url: playlist.coverUrl,
        size: 44,
        radius: 8,
        icon: Icons.queue_music_rounded,
      ),
      title: Text(
        playlist.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: added ? AppColors.accent : AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        '${playlist.trackCount} lagu',
        style: const TextStyle(color: AppColors.textSecondary),
      ),
      trailing: Icon(
        added ? Icons.check_circle_rounded : Icons.add_circle_outline_rounded,
        color: added ? AppColors.accent : AppColors.textSecondary,
      ),
      onTap: onToggle,
    );
  }
}
