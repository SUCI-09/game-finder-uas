import 'package:flutter/material.dart';

import 'package:game_finder/model/game.dart';

import 'package:game_finder/services/favorite_store.dart';

class FavoriteButton extends StatefulWidget {
  final Game game;
  final FavoriteStore favorites;
  final bool compact;

  const FavoriteButton({
    super.key,
    required this.game,
    required this.favorites,
    this.compact = false,
  });

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  bool _saving = false;

  Future<void> _toggle() async {
    setState(() => _saving = true);
    try {
      final isFavorite = await widget.favorites.toggle(widget.game);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isFavorite
                  ? 'Game ditambahkan ke favorit.'
                  : 'Game dihapus dari favorit.',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Favorit gagal disimpan: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.favorites,
    builder: (context, _) {
      final selected = widget.favorites.contains(widget.game.id);
      return IconButton(
        tooltip: selected ? 'Hapus dari favorit' : 'Tambah ke favorit',
        visualDensity: widget.compact ? VisualDensity.compact : null,
        onPressed: _saving ? null : _toggle,
        icon: _saving
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(
                selected ? Icons.favorite_rounded : Icons.favorite_border,
                color: selected ? Colors.redAccent : null,
              ),
      );
    },
  );
}
