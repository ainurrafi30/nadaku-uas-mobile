import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/theme.dart';
import '../models/track.dart';
import '../screens/album_screen.dart';
import '../screens/artist_screen.dart';
import 'add_to_playlist_sheet.dart';
import 'cover_image.dart';

enum _TrackAction { addToPlaylist, viewArtist, viewAlbum }

/// Baris lagu: sampul, judul, artis, penanda sedang diputar, tombol favorit,
/// dan menu opsi (tambah ke playlist, lihat artis, lihat album).
class TrackTile extends StatelessWidget {
  const TrackTile({
    super.key,
    required this.track,
    required this.onPlay,
    this.number,
    this.showArtistAction = true,
    this.showAlbumAction = true,
  });

  final Track track;
  final VoidCallback onPlay;

  /// Jika diisi, nomor urut ditampilkan menggantikan sampul (halaman album).
  final int? number;

  /// Menampilkan item menu "Lihat artis" (disembunyikan di halaman artis itu sendiri).
  final bool showArtistAction;

  /// Menampilkan item menu "Lihat album" (disembunyikan di halaman album itu sendiri).
  final bool showAlbumAction;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[scope.player, scope.favorites]),
      builder: (context, _) {
        final isCurrent = scope.player.isCurrent(track);
        final isFavorite = scope.favorites.isFavorite(track);
        final available = track.hasPreview;

        final Color titleColor;
        if (!available) {
          titleColor = AppColors.textSecondary;
        } else if (isCurrent) {
          titleColor = AppColors.accent;
        } else {
          titleColor = AppColors.textPrimary;
        }

        return ListTile(
          contentPadding: const EdgeInsets.only(left: 16, right: 4),
          onTap: available ? onPlay : () => _showUnavailable(context),
          leading: number == null
              ? CoverImage(url: track.album.coverMedium, size: 52, radius: 6)
              : SizedBox(
                  width: 32,
                  child: Center(
                    child: Text(
                      '$number',
                      style: TextStyle(
                        color:
                            isCurrent ? AppColors.accent : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
          title: Text(
            track.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: titleColor, fontWeight: FontWeight.w600),
          ),
          subtitle: Row(
            children: [
              if (track.explicit)
                const Padding(
                  padding: EdgeInsets.only(right: 6),
                  child: _ExplicitBadge(),
                ),
              Expanded(
                child: Text(
                  available ? track.artist.name : 'Preview tidak tersedia',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isCurrent && scope.player.isPlaying)
                const Icon(
                  Icons.graphic_eq_rounded,
                  color: AppColors.accent,
                  size: 22,
                ),
              IconButton(
                tooltip: isFavorite
                    ? 'Hapus dari favorit'
                    : 'Tambahkan ke favorit',
                onPressed: () => scope.favorites.toggle(track),
                icon: Icon(
                  isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFavorite ? AppColors.heart : AppColors.textSecondary,
                ),
              ),
              PopupMenuButton<_TrackAction>(
                tooltip: 'Opsi lagu',
                color: AppColors.surfaceHigh,
                icon: const Icon(
                  Icons.more_vert_rounded,
                  color: AppColors.textSecondary,
                ),
                onSelected: (action) => _handleAction(context, action),
                itemBuilder: (context) => <PopupMenuEntry<_TrackAction>>[
                  const PopupMenuItem<_TrackAction>(
                    value: _TrackAction.addToPlaylist,
                    child: Text('Tambah ke playlist'),
                  ),
                  if (showArtistAction && track.artist.id != 0)
                    const PopupMenuItem<_TrackAction>(
                      value: _TrackAction.viewArtist,
                      child: Text('Lihat artis'),
                    ),
                  if (showAlbumAction && track.album.id != 0)
                    const PopupMenuItem<_TrackAction>(
                      value: _TrackAction.viewAlbum,
                      child: Text('Lihat album'),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _handleAction(BuildContext context, _TrackAction action) {
    if (action == _TrackAction.addToPlaylist) {
      showAddToPlaylistSheet(context, track);
    } else if (action == _TrackAction.viewArtist) {
      ArtistScreen.open(context, id: track.artist.id, name: track.artist.name);
    } else {
      AlbumScreen.open(context, id: track.album.id, title: track.album.title);
    }
  }

  static void _showUnavailable(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Preview untuk lagu ini tidak tersedia.')),
    );
  }
}

class _ExplicitBadge extends StatelessWidget {
  const _ExplicitBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(
        color: AppColors.textSecondary,
        borderRadius: BorderRadius.circular(3),
      ),
      child: const Text(
        'E',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: AppColors.background,
        ),
      ),
    );
  }
}
