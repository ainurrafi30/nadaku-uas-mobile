import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/theme.dart';
import '../models/playlist.dart';
import '../widgets/cover_image.dart';
import '../widgets/mini_player.dart';
import '../widgets/playlist_menu_button.dart';
import '../widgets/state_views.dart';
import '../widgets/track_tile.dart';

/// Detail playlist: daftar lagu, tombol putar, dan geser untuk menghapus lagu.
class PlaylistDetailScreen extends StatelessWidget {
  const PlaylistDetailScreen({super.key, required this.playlistId});

  final String playlistId;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);

    return ListenableBuilder(
      listenable: scope.playlists,
      builder: (context, _) {
        final playlist = scope.playlists.byId(playlistId);

        if (playlist == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyView(
              icon: Icons.playlist_remove_rounded,
              title: 'Playlist tidak ditemukan',
              message: 'Playlist ini sudah dihapus.',
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(playlist.name),
            actions: [
              PlaylistMenuButton(
                playlist: playlist,
                onDeleted: () {
                  if (context.mounted) Navigator.of(context).pop();
                },
              ),
            ],
          ),
          body: _PlaylistBody(playlist: playlist),
          bottomNavigationBar: const SafeArea(top: false, child: MiniPlayer()),
        );
      },
    );
  }
}

class _PlaylistBody extends StatelessWidget {
  const _PlaylistBody({required this.playlist});

  final Playlist playlist;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final tracks = playlist.tracks;

    if (tracks.isEmpty) {
      return const EmptyView(
        icon: Icons.queue_music_rounded,
        title: 'Playlist masih kosong',
        message:
            'Tambahkan lagu lewat ikon titik tiga pada daftar lagu, lalu pilih Tambah ke playlist.',
      );
    }

    final firstPlayable = tracks.indexWhere((track) => track.hasPreview);

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              CoverImage(
                url: playlist.coverUrl,
                size: 96,
                radius: 12,
                icon: Icons.queue_music_rounded,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${playlist.trackCount} lagu',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 10),
                    if (firstPlayable >= 0)
                      FilledButton.icon(
                        onPressed: () => scope.player
                            .playQueue(tracks, tracks[firstPlayable]),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Putar playlist'),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            'Geser lagu ke kiri untuk menghapusnya dari playlist.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ),
        for (final (index, track) in tracks.indexed)
          Dismissible(
            key: ValueKey<String>('${playlist.id}-${track.id}'),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 24),
              color: const Color(0x33FF8A80),
              child: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.danger,
              ),
            ),
            onDismissed: (_) {
              scope.playlists.removeTrack(playlist.id, track.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Dihapus dari ${playlist.name}'),
                  action: SnackBarAction(
                    label: 'Urungkan',
                    onPressed: () => scope.playlists.addTrack(
                      playlist.id,
                      track,
                      index: index,
                    ),
                  ),
                ),
              );
            },
            child: TrackTile(
              track: track,
              onPlay: () => scope.player.playQueue(tracks, track),
            ),
          ),
      ],
    );
  }
}
