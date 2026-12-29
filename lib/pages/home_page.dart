import 'package:flutter/material.dart';

import '../model/game.dart';
import '../services/favorite_store.dart';
import '../widgets/favorite_button.dart';
import '../widgets/game_finder_theme.dart';
import '../widgets/redesign_components.dart';
import '../widgets/shared.dart';

class HomePage extends StatefulWidget {
  final Future<List<Game>> games;
  final FavoriteStore favorites;
  final ValueChanged<String> onSearch;
  final VoidCallback onExplore;
  final ValueChanged<Game> onOpenDetail;
  final Future<void> Function() onRefresh;
  final String searchQuery;
  final String selectedGenre;
  final String selectedPlatform;
  final ValueChanged<String> onSelectGenre;
  final ValueChanged<String> onSelectPlatform;

  const HomePage({
    super.key,
    required this.games,
    required this.favorites,
    required this.onSearch,
    required this.onExplore,
    required this.onOpenDetail,
    required this.onRefresh,
    required this.searchQuery,
    required this.selectedGenre,
    required this.selectedPlatform,
    required this.onSelectGenre,
    required this.onSelectPlatform,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _search = TextEditingController();

  @override
  void didUpdateWidget(covariant HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery &&
        _search.text != widget.searchQuery) {
      _search.value = TextEditingValue(
        text: widget.searchQuery,
        selection: TextSelection.collapsed(offset: widget.searchQuery.length),
      );
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Game>>(
    future: widget.games,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return StatusPanel(
          message: snapshot.error.toString(),
          retry: widget.onRefresh,
        );
      }
      final games = snapshot.data ?? const <Game>[];
      if (games.isEmpty) {
        return StatusPanel(
          message: 'Belum ada game dari server.',
          retry: widget.onRefresh,
        );
      }

      final genres =
          games
              .map((game) => game.genre)
              .where((v) => v.isNotEmpty)
              .toSet()
              .toList()
            ..sort();
      final featured = games.take(8).toList();
      final recommendations = games.skip(8).take(8).toList();

      return RefreshIndicator(
        onRefresh: widget.onRefresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _welcome(games.length)),
            SliverToBoxAdapter(child: _searchBox()),
            SliverToBoxAdapter(child: _promoBanner()),
            SliverToBoxAdapter(child: _platforms(games)),
            SliverToBoxAdapter(child: _genreChips(genres)),
            SliverToBoxAdapter(
              child: SectionHeading('Sorotan game', onAction: widget.onExplore),
            ),
            SliverToBoxAdapter(child: _featuredList(featured)),
            SliverToBoxAdapter(
              child: SectionHeading(
                'Jelajahi genre',
                onAction: widget.onExplore,
              ),
            ),
            SliverToBoxAdapter(child: _genreGrid(genres)),
            SliverToBoxAdapter(
              child: SectionHeading(
                'Rekomendasi gratis',
                onAction: widget.onExplore,
              ),
            ),
            SliverList.builder(
              itemCount: recommendations.length,
              itemBuilder: (context, index) => GameListTile(
                game: recommendations[index],
                favorites: widget.favorites,
                onTap: () => widget.onOpenDetail(recommendations[index]),
              ),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 10, 16, 20),
                child: Center(child: SourceCredit()),
              ),
            ),
          ],
        ),
      );
    },
  );

  Widget _welcome(int count) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Selamat datang kembali 👋',
          style: TextStyle(color: GameFinderTheme.muted),
        ),
        const SizedBox(height: 5),
        Text('Halo, Gamers!', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 5),
        Text(
          'Jelajahi $count game gratis untuk PC dan browser.',
          style: const TextStyle(color: GameFinderTheme.muted),
        ),
      ],
    ),
  );

  Widget _searchBox() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
    child: TextField(
      controller: _search,
      onChanged: widget.onSearch,
      onSubmitted: (_) => widget.onExplore(),
      textInputAction: TextInputAction.search,
      decoration: const InputDecoration(
        prefixIcon: Icon(Icons.search_rounded),
        hintText: 'Cari game, genre, atau developer...',
      ),
    ),
  );

  Widget _promoBanner() => Container(
    margin: const EdgeInsets.fromLTRB(20, 12, 20, 4),
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      gradient: const LinearGradient(
        colors: [GameFinderTheme.violet, Color(0xFF258FDE), Color(0xFF18B7C8)],
      ),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Game gratis pilihan 🎮',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Temukan game PC dan browser dari katalog FreeToGame.',
                style: TextStyle(color: Colors.white, height: 1.35),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: widget.onExplore,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: GameFinderTheme.violet,
                ),
                child: const Text('Mulai jelajahi'),
              ),
            ],
          ),
        ),
        const Icon(
          Icons.sports_esports_rounded,
          size: 54,
          color: Color(0x66FFFFFF),
        ),
      ],
    ),
  );

  Widget _platforms(List<Game> games) {
    final availablePlatforms = <String>{};
    for (final game in games) {
      final platform = game.platform.toLowerCase();
      if (platform.contains('pc')) availablePlatforms.add('PC / Laptop');
      if (platform.contains('browser')) availablePlatforms.add('Browser');
      if (platform.contains('mobile') ||
          platform.contains('android') ||
          platform.contains('ios')) {
        availablePlatforms.add('HP / Mobile');
      }
    }
    final platforms = <String>[
      'Semua',
      'HP / Mobile',
      if (availablePlatforms.contains('PC / Laptop')) 'PC / Laptop',
      if (availablePlatforms.contains('Browser')) 'Browser',
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading('Platform'),
          SizedBox(
            height: 46,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              children: platforms
                  .map(
                    (platform) => FilterPill(
                      label: platform,
                      selected: widget.selectedPlatform == platform,
                      emoji: platform == 'HP / Mobile'
                          ? '📱'
                          : platform == 'PC / Laptop'
                          ? '💻'
                          : platform == 'Browser'
                          ? '🌐'
                          : '🎮',
                      onTap: () => widget.onSelectPlatform(platform),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _genreChips(List<String> genres) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SectionHeading('Genre favoritmu'),
      SizedBox(
        height: 46,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          scrollDirection: Axis.horizontal,
          children: [
            FilterPill(
              label: 'Semua',
              selected: widget.selectedGenre == 'Semua genre',
              emoji: '✨',
              onTap: () => widget.onSelectGenre('Semua genre'),
            ),
            ...genres
                .take(12)
                .map(
                  (genre) => FilterPill(
                    label: genre,
                    selected: widget.selectedGenre == genre,
                    emoji: _emojiForGenre(genre),
                    onTap: () => widget.onSelectGenre(genre),
                  ),
                ),
          ],
        ),
      ),
    ],
  );

  Widget _featuredList(List<Game> games) => SizedBox(
    height: 198,
    child: ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      scrollDirection: Axis.horizontal,
      itemCount: games.length,
      separatorBuilder: (_, index) => const SizedBox(width: 12),
      itemBuilder: (context, index) {
        final game = games[index];
        return SizedBox(
          width: 175,
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => widget.onOpenDetail(game),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: GameImage(game.thumbnail)),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(11, 5, 4, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            game.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        FavoriteButton(
                          game: game,
                          favorites: widget.favorites,
                          compact: true,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                    child: Text(
                      '${game.platform} · ${game.genre}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: GameFinderTheme.muted,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );

  Widget _genreGrid(List<String> genres) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Wrap(
      spacing: 10,
      runSpacing: 10,
      children: genres
          .take(8)
          .map(
            (genre) => SizedBox(
              width: (MediaQuery.sizeOf(context).width - 50) / 4,
              child: InkWell(
                onTap: widget.onExplore,
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 5,
                  ),
                  decoration: BoxDecoration(
                    color: GameFinderTheme.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: GameFinderTheme.border),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          gradient: const LinearGradient(
                            colors: [
                              GameFinderTheme.violet,
                              GameFinderTheme.cyan,
                            ],
                          ),
                        ),
                        child: Center(
                          child: Text(
                            _emojiForGenre(genre) ?? '🎮',
                            style: const TextStyle(fontSize: 20),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        genre,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          )
          .toList(),
    ),
  );

  String? _emojiForGenre(String genre) {
    final value = genre.toLowerCase();
    if (value.contains('rpg')) return '⚔️';
    if (value.contains('shooter')) return '🎯';
    if (value.contains('moba')) return '🛡️';
    if (value.contains('strategy')) return '🧠';
    if (value.contains('racing')) return '🏎️';
    if (value.contains('simulation')) return '🏠';
    if (value.contains('action')) return '⭐';
    if (value.contains('sports')) return '🏆';
    return '✨';
  }
}
