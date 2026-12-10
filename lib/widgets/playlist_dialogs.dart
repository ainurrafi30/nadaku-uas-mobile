import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/theme.dart';
import '../models/playlist.dart';

/// Dialog satu kolom untuk memasukkan nama playlist. Mengembalikan nama yang
/// sudah dirapikan, atau null jika pengguna membatalkan.
Future<String?> showPlaylistNameDialog(
  BuildContext context, {
  required String title,
  required String confirmLabel,
  String initialName = '',
}) {
  return showDialog<String>(
    context: context,
    builder: (dialogContext) => _PlaylistNameDialog(
      title: title,
      confirmLabel: confirmLabel,
      initialName: initialName,
    ),
  );
}

class _PlaylistNameDialog extends StatefulWidget {
  const _PlaylistNameDialog({
    required this.title,
    required this.confirmLabel,
    required this.initialName,
  });

  final String title;
  final String confirmLabel;
  final String initialName;

  @override
  State<_PlaylistNameDialog> createState() => _PlaylistNameDialogState();
}

class _PlaylistNameDialogState extends State<_PlaylistNameDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialName);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 40,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        decoration: const InputDecoration(hintText: 'Nama playlist'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _controller,
          builder: (context, value, _) {
            return FilledButton(
              onPressed: value.text.trim().isEmpty ? null : _submit,
              child: Text(widget.confirmLabel),
            );
          },
        ),
      ],
    );
  }
}

/// Meminta nama lalu membuat playlist baru. Null jika dibatalkan.
Future<Playlist?> promptCreatePlaylist(BuildContext context) async {
  final name = await showPlaylistNameDialog(
    context,
    title: 'Playlist baru',
    confirmLabel: 'Buat',
  );
  if (name == null || !context.mounted) return null;
  return AppScope.of(context).playlists.create(name);
}

/// Meminta nama baru lalu menyimpannya.
Future<void> promptRenamePlaylist(BuildContext context, Playlist playlist) async {
  final name = await showPlaylistNameDialog(
    context,
    title: 'Ubah nama playlist',
    confirmLabel: 'Simpan',
    initialName: playlist.name,
  );
  if (name == null || !context.mounted) return;
  AppScope.of(context).playlists.rename(playlist.id, name);
}

/// Meminta konfirmasi lalu menghapus playlist. Mengembalikan true bila terhapus.
Future<bool> promptDeletePlaylist(BuildContext context, Playlist playlist) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Hapus playlist?'),
        content: Text(
          'Playlist “${playlist.name}” beserta daftar lagunya akan dihapus dari perangkat.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: AppColors.onAccent,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      );
    },
  );

  if (confirmed != true || !context.mounted) return false;
  AppScope.of(context).playlists.delete(playlist.id);
  return true;
}
