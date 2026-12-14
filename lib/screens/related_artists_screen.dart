import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/artist.dart';
import '../widgets/cover_image.dart';
import '../widgets/mini_player.dart';
import '../widgets/state_views.dart';
import 'artist_screen.dart';

/// Halaman baru UAS: daftar artis yang serupa dengan artis yang sedang dibuka.
///
/// Data diambil dari Deezer API (/artist/{id}/related) dan ditangani dengan
/// FutureBuilder untuk kondisi loading, success, dan error.
class RelatedArtistsScreen extends StatefulWidget {
  const RelatedArtistsScreen({
    super.key,
    required this.artistId,
    this.artistName,
  });

  final int artistId;
  final String? artistName;

  @override
  State<RelatedArtistsScreen> createState() => _RelatedArtistsScreenState();
}

class _RelatedArtistsScreenState extends State<RelatedArtistsScreen> {
  late Future<List<Artist>> _future;

  @override
  void initState() {
    super.initState();
    _future = AppScope.of(context).api.fetchRelatedArtists(widget.artistId);
  }

  void _reload() {
    setState(() {
      _future = AppScope.of(context).api.fetchRelatedArtists(widget.artistId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.artistName;

    return Scaffold(
      appBar: AppBar(
        title: Text(name == null ? 'Artis serupa' : 'Serupa dengan $name'),
      ),
      body: FutureBuilder<List<Artist>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView(message: 'Mencari artis serupa…');
          }
          if (snapshot.hasError) {
            return ErrorView(error: snapshot.error!, onRetry: _reload);
          }

          final artists = snapshot.data ?? const <Artist>[];
          if (artists.isEmpty) {
            return const EmptyView(
              icon: Icons.people_outline_rounded,
              title: 'Belum ada artis serupa',
              message: 'Deezer belum memiliki rekomendasi untuk artis ini.',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: artists.length,
            itemBuilder: (context, index) {
              final artist = artists[index];
              final fans = artist.fans;
              return ListTile(
                key: ValueKey<int>(artist.id),
                leading: CoverImage(
                  url: artist.pictureMedium,
                  size: 52,
                  circle: true,
                  icon: Icons.person_rounded,
                ),
                title: Text(
                  artist.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: fans == null
                    ? null
                    : Text(
                        '${formatCompact(fans)} penggemar',
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                trailing: const Icon(Icons.chevron_right_rounded),
                // Membuka profil artis tersebut (navigasi antarhalaman).
                onTap: () => ArtistScreen.open(
                  context,
                  id: artist.id,
                  name: artist.name,
                ),
              );
            },
          );
        },
      ),
      bottomNavigationBar: const SafeArea(top: false, child: MiniPlayer()),
    );
  }
}
