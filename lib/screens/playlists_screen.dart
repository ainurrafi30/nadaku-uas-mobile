import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/theme.dart';
import '../navigation/app_routes.dart';
import '../widgets/cover_image.dart';
import '../widgets/playlist_dialogs.dart';
import '../widgets/playlist_menu_button.dart';
import '../widgets/state_views.dart';

/// Tab "Playlist": daftar playlist buatan pengguna.
class PlaylistsScreen extends StatelessWidget {
  const PlaylistsScreen({super.key});

  Future<void> _create(BuildContext context) async {
    final playlist = await promptCreatePlaylist(context);
    if (playlist == null || !context.mounted) return;

    // Setelah dibuat, langsung buka halaman detail playlist tersebut.
    await Navigator.of(context).pushNamed<void>(
      AppRoutes.playlist,
      arguments: PlaylistArgs(playlistId: playlist.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final playlists = AppScope.of(context).playlists;

    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: playlists,
        builder: (context, _) {
          final items = playlists.items;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text(
                  'Playlist saya',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        items.isEmpty
                            ? 'Kelompokkan lagu sesuai suasana Anda'
                            : '${items.length} playlist tersimpan di perangkat',
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => _create(context),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Playlist baru'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? const EmptyView(
                        icon: Icons.library_music_outlined,
                        title: 'Belum ada playlist',
                        message:
                            'Buat playlist pertama Anda, lalu tambahkan lagu lewat ikon titik tiga pada daftar lagu.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final playlist = items[index];
                          return ListTile(
                            key: ValueKey<String>(playlist.id),
                            contentPadding:
                                const EdgeInsets.only(left: 16, right: 4),
                            leading: CoverImage(
                              url: playlist.coverUrl,
                              size: 56,
                              radius: 8,
                              icon: Icons.queue_music_rounded,
                            ),
                            title: Text(
                              playlist.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text(
                              '${playlist.trackCount} lagu',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            trailing: PlaylistMenuButton(playlist: playlist),
                            onTap: () => Navigator.of(context).pushNamed<void>(
                              AppRoutes.playlist,
                              arguments: PlaylistArgs(playlistId: playlist.id),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
