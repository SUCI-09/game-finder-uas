import 'package:flutter/material.dart';

import '../model/game.dart';
import '../services/favorite_store.dart';
import '../services/game_api.dart';
import '../widgets/redesign_components.dart';
import 'explore_page.dart';
import 'favorites_page.dart';
import 'home_page.dart';

class AppShell extends StatefulWidget {
  final GameApi api;
  final FavoriteStore favorites;
  final ValueNotifier<int> tabIndex;
  const AppShell({
    super.key,
    required this.api,
    required this.favorites,
    required this.tabIndex,
  });

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  String _query = '';
  String _genreFilter = 'Semua genre';
  String _platformFilter = 'Semua';
  late Future<List<Game>> _games;

  @override
  void initState() {
    super.initState();
    _games = widget.api.fetchGames();
  }

  Future<void> _reload() async {
    final next = widget.api.fetchGames();
    setState(() => _games = next);
    try {
      await next;
    } catch (_) {
      // Status dan tombol coba lagi dikelola oleh halaman yang memuat data.
    }
  }

  void _selectTab(int index) {
    FocusManager.instance.primaryFocus?.unfocus();
    widget.tabIndex.value = index;
  }

  void _searchFromHome(String value) {
    setState(() => _query = value);
  }

  void _setGenre(String value) {
    setState(() => _genreFilter = value);
    widget.tabIndex.value = 1;
  }

  void _setPlatform(String value) {
    setState(() => _platformFilter = value);
    widget.tabIndex.value = 1;
  }

  void _openDetail(Game game) {
    Navigator.pushNamed(context, '/detail', arguments: game.id);
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: widget.tabIndex,
    builder: (context, tab, _) => Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            BrandHeader(onFavoriteTap: () => _selectTab(2)),
            Expanded(
              child: IndexedStack(
                index: tab,
                children: [
                  HomePage(
                    games: _games,
                    favorites: widget.favorites,
                    onSearch: _searchFromHome,
                    onExplore: () => _selectTab(1),
                    onOpenDetail: _openDetail,
                    onRefresh: _reload,
                    searchQuery: _query,
                    selectedGenre: _genreFilter,
                    selectedPlatform: _platformFilter,
                    onSelectGenre: _setGenre,
                    onSelectPlatform: _setPlatform,
                  ),
                  ExplorePage(
                    games: _games,
                    favorites: widget.favorites,
                    searchQuery: _query,
                    selectedGenre: _genreFilter,
                    selectedPlatform: _platformFilter,
                    onSearchChanged: (value) => setState(() => _query = value),
                    onGenreChanged: (value) =>
                        setState(() => _genreFilter = value),
                    onPlatformChanged: (value) =>
                        setState(() => _platformFilter = value),
                    onOpenDetail: _openDetail,
                    onRefresh: _reload,
                  ),
                  FavoritesPage(
                    favorites: widget.favorites,
                    onOpenDetail: _openDetail,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomBar(
        selectedIndex: tab,
        onSelected: _selectTab,
      ),
    ),
  );
}
