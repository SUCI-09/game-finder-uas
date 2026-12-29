import 'package:flutter/material.dart';

import '../model/game.dart';
import '../services/favorite_store.dart';
import '../widgets/game_finder_theme.dart';
import '../widgets/redesign_components.dart';
import '../widgets/shared.dart';

class ExplorePage extends StatefulWidget {
  final Future<List<Game>> games;
  final FavoriteStore favorites;
  final String searchQuery;
  final String selectedGenre;
  final String selectedPlatform;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onGenreChanged;
  final ValueChanged<String> onPlatformChanged;
  final ValueChanged<Game> onOpenDetail;
  final Future<void> Function() onRefresh;

  const ExplorePage({
    super.key,
    required this.games,
    required this.favorites,
    required this.searchQuery,
    required this.selectedGenre,
    required this.selectedPlatform,
    required this.onSearchChanged,
    required this.onGenreChanged,
    required this.onPlatformChanged,
    required this.onOpenDetail,
    required this.onRefresh,
  });

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  late final TextEditingController _search = TextEditingController(
    text: widget.searchQuery,
  );
  String _sort = 'Terbaru';

  @override
  void didUpdateWidget(covariant ExplorePage oldWidget) {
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
      final allGames = snapshot.data ?? const <Game>[];
      final genres =
          allGames
              .map((game) => game.genre)
              .where((item) => item.isNotEmpty)
              .toSet()
              .toList()
            ..sort();
      final games = _filter(allGames);

      return RefreshIndicator(
        onRefresh: widget.onRefresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: PageTitle(
                'Jelajahi Game',
                'Cari game gratis, lalu saring berdasarkan genre dan platform.',
              ),
            ),
            SliverToBoxAdapter(child: _searchField()),
            SliverToBoxAdapter(child: _sortMenu()),
            SliverToBoxAdapter(child: _platformFilters()),
            SliverToBoxAdapter(child: _genreFilters(genres)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Text(
                  '${games.length} game ditemukan',
                  style: const TextStyle(color: GameFinderTheme.muted),
                ),
              ),
            ),
            if (games.isEmpty && widget.selectedPlatform == 'HP / Mobile')
              const SliverFillRemaining(
                hasScrollBody: false,
                child: StatusPanel(
                  message:
                      'Belum ada data game HP/Mobile dari FreeToGame. Sumber ini saat ini mencantumkan game PC dan browser.',
                  icon: Icons.phone_android_rounded,
                ),
              )
            else if (games.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: StatusPanel(
                  message: 'Game tidak ditemukan. Ubah pencarian atau filter.',
                  icon: Icons.search_off_rounded,
                ),
              )
            else
              SliverList.builder(
                itemCount: games.length,
                itemBuilder: (context, index) => GameListTile(
                  game: games[index],
                  favorites: widget.favorites,
                  onTap: () => widget.onOpenDetail(games[index]),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
          ],
        ),
      );
    },
  );

  List<Game> _filter(List<Game> source) {
    final query = widget.searchQuery.trim().toLowerCase();
    final games = source.where((game) {
      final text =
          '${game.title} ${game.genre} ${game.developer} ${game.publisher}'
              .toLowerCase();
      final platform = game.platform.toLowerCase();
      final matchesPlatform =
          widget.selectedPlatform == 'Semua' ||
          (widget.selectedPlatform == 'PC / Laptop' &&
              platform.contains('pc')) ||
          (widget.selectedPlatform == 'Browser' &&
              platform.contains('browser')) ||
          (widget.selectedPlatform == 'HP / Mobile' &&
              (platform.contains('mobile') ||
                  platform.contains('android') ||
                  platform.contains('ios')));
      return text.contains(query) &&
          (widget.selectedGenre == 'Semua genre' ||
              game.genre == widget.selectedGenre) &&
          matchesPlatform;
    }).toList();

    games.sort((a, b) {
      if (_sort == 'A-Z') {
        return a.title.toLowerCase().compareTo(b.title.toLowerCase());
      }
      final byDate = b.releaseDate.compareTo(a.releaseDate);
      return byDate != 0
          ? byDate
          : a.title.toLowerCase().compareTo(b.title.toLowerCase());
    });
    return games;
  }

  Widget _searchField() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
    child: TextField(
      controller: _search,
      onChanged: widget.onSearchChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search_rounded),
        hintText: 'Cari judul, genre, atau developer...',
        suffixIcon: widget.searchQuery.isEmpty
            ? null
            : IconButton(
                onPressed: () {
                  _search.clear();
                  widget.onSearchChanged('');
                },
                icon: const Icon(Icons.close_rounded),
              ),
      ),
    ),
  );

  Widget _sortMenu() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: DropdownButtonFormField<String>(
      initialValue: _sort,
      decoration: const InputDecoration(
        prefixIcon: Icon(Icons.sort_rounded),
        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      ),
      dropdownColor: GameFinderTheme.surfaceRaised,
      items: const [
        DropdownMenuItem(
          value: 'Terbaru',
          child: Text('Tanggal rilis terbaru'),
        ),
        DropdownMenuItem(value: 'A-Z', child: Text('Nama game A-Z')),
      ],
      onChanged: (value) => setState(() => _sort = value ?? 'Terbaru'),
    ),
  );

  Widget _platformFilters() => SizedBox(
    height: 52,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      scrollDirection: Axis.horizontal,
      children: [
        for (final platform in [
          'Semua',
          'HP / Mobile',
          'PC / Laptop',
          'Browser',
        ])
          FilterPill(
            label: platform,
            selected: widget.selectedPlatform == platform,
            emoji: platform == 'HP / Mobile'
                ? '📱'
                : platform == 'PC / Laptop'
                ? '💻'
                : platform == 'Browser'
                ? '🌐'
                : '🎮',
            onTap: () => widget.onPlatformChanged(platform),
          ),
      ],
    ),
  );

  Widget _genreFilters(List<String> genres) => SizedBox(
    height: 52,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(20, 7, 20, 0),
      scrollDirection: Axis.horizontal,
      children: [
        FilterPill(
          label: 'Semua genre',
          selected: widget.selectedGenre == 'Semua genre',
          emoji: '✨',
          onTap: () => widget.onGenreChanged('Semua genre'),
        ),
        ...genres.map(
          (genre) => FilterPill(
            label: genre,
            selected: widget.selectedGenre == genre,
            emoji: '🎮',
            onTap: () => widget.onGenreChanged(genre),
          ),
        ),
      ],
    ),
  );
}
