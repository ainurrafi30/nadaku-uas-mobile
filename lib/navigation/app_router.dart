import 'package:flutter/material.dart';

import '../screens/album_screen.dart';
import '../screens/artist_screen.dart';
import '../screens/main_shell.dart';
import '../screens/not_found_screen.dart';
import '../screens/player_screen.dart';
import '../screens/playlist_detail_screen.dart';
import '../screens/related_artists_screen.dart';
import 'app_routes.dart';

/// Tabel rute terpusat: memetakan nama rute (dan argumennya) ke halaman.
class AppRouter {
  const AppRouter._();

  /// Dipakai MaterialApp.onGenerateRoute. Mengembalikan null untuk rute yang
  /// tidak dikenal atau argumennya tidak sesuai, sehingga Navigator
  /// meneruskannya ke [onUnknownRoute].
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final name = settings.name;
    final args = settings.arguments;

    if (name == AppRoutes.home) {
      return _page(settings, const MainShell());
    }
    if (name == AppRoutes.player) {
      return _slideUp(settings, const PlayerScreen());
    }
    if (name == AppRoutes.artist && args is ArtistArgs) {
      return _page(
        settings,
        ArtistScreen(artistId: args.id, initialName: args.name),
      );
    }
    if (name == AppRoutes.album && args is AlbumArgs) {
      return _page(
        settings,
        AlbumScreen(albumId: args.id, initialTitle: args.title),
      );
    }
    if (name == AppRoutes.playlist && args is PlaylistArgs) {
      return _page(
        settings,
        PlaylistDetailScreen(playlistId: args.playlistId),
      );
    }
    if (name == AppRoutes.relatedArtists && args is RelatedArtistsArgs) {
      return _page(
        settings,
        RelatedArtistsScreen(
          artistId: args.artistId,
          artistName: args.artistName,
        ),
      );
    }
    return null;
  }

  /// Halaman cadangan saat rute tidak ditemukan.
  static Route<dynamic> onUnknownRoute(RouteSettings settings) {
    return _page(
      settings,
      NotFoundScreen(routeName: settings.name ?? '(tanpa nama)'),
    );
  }

  static Route<dynamic> _page(RouteSettings settings, Widget child) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (context) => child,
    );
  }

  /// Transisi geser dari bawah, dipakai untuk halaman Sedang diputar.
  static Route<dynamic> _slideUp(RouteSettings settings, Widget child) {
    return PageRouteBuilder<void>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (context, animation, secondaryAnimation) => child,
      transitionsBuilder: (context, animation, secondaryAnimation, page) {
        final offset = Tween<Offset>(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeOutCubic)).animate(animation);
        return SlideTransition(position: offset, child: page);
      },
    );
  }
}
