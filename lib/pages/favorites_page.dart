import 'package:flutter/material.dart';

import '../model/game.dart';
import '../services/favorite_store.dart';
import '../widgets/game_finder_theme.dart';
import '../widgets/redesign_components.dart';
import '../widgets/shared.dart';

class FavoritesPage extends StatefulWidget {
  final FavoriteStore favorites;
  final ValueChanged<Game> onOpenDetail;
  const FavoritesPage({
    super.key,
    required this.favorites,
    required this.onOpenDetail,
  });

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  late Future<void> _ready;

  @override
  void initState() {
    super.initState();
    _ready = widget.favorites.load();
  }

  void _retry() => setState(() => _ready = widget.favorites.load());

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: _ready,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return StatusPanel(
          message: 'Favorit belum dapat dibaca dari perangkat.',
          retry: _retry,
        );
      }
      return AnimatedBuilder(
        animation: widget.favorites,
        builder: (context, _) {
          final games = widget.favorites.games;
          return Column(
            children: [
              PageTitle(
                'Favoritku 💖',
                '${games.length} game tersimpan — ketuk kartu untuk detail.',
              ),
              if (widget.favorites.recoveredCorruptData) _recoveryMessage(),
              if (games.isEmpty)
                const Expanded(
                  child: StatusPanel(
                    message:
                        'Belum ada game tersimpan. Tambahkan game dari halaman Jelajahi.',
                    icon: Icons.favorite_border_rounded,
                  ),
                )
              else
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(top: 8, bottom: 16),
                    itemCount: games.length,
                    itemBuilder: (context, index) =>
                        _favoriteCard(games[index]),
                  ),
                ),
            ],
          );
        },
      );
    },
  );

  Widget _recoveryMessage() => Container(
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFF493A25),
      borderRadius: BorderRadius.circular(14),
    ),
    child: const Text(
      'Ada data favorit tersimpan yang tidak dapat dibaca. Data yang masih bisa dipulihkan tetap ditampilkan.',
      style: TextStyle(color: Color(0xFFFFD98A), fontSize: 12),
    ),
  );

  Widget _favoriteCard(Game game) => Card(
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
    child: InkWell(
      onTap: () => widget.onOpenDetail(game),
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(11),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: SizedBox(
                width: 74,
                height: 74,
                child: SquareGameImage(game.thumbnail),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    game.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${game.genre}  •  ${game.platform}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: GameFinderTheme.muted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    game.developer.isEmpty
                        ? 'Developer belum tersedia'
                        : game.developer,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: GameFinderTheme.muted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: () async {
                try {
                  await widget.favorites.toggle(game);
                } catch (error) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Favorit gagal diperbarui: $error')),
                  );
                }
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: GameFinderTheme.pink,
                side: const BorderSide(color: GameFinderTheme.pink),
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
              child: const Text('Hapus'),
            ),
          ],
        ),
      ),
    ),
  );
}
