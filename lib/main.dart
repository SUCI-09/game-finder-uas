import 'package:flutter/material.dart';

import 'pages/app_shell.dart';
import 'pages/detail_page.dart';
import 'services/favorite_store.dart';
import 'services/game_api.dart';
import 'widgets/game_finder_theme.dart';

void main() => runApp(const GameFinderApp());

class GameFinderApp extends StatefulWidget {
  final GameApi? api;
  const GameFinderApp({super.key, this.api});

  @override
  State<GameFinderApp> createState() => _GameFinderAppState();
}

class _GameFinderAppState extends State<GameFinderApp> {
  late final GameApi _api = widget.api ?? GameApi();
  late final FavoriteStore _favorites = FavoriteStore();
  final ValueNotifier<int> _tabIndex = ValueNotifier(0);

  @override
  void dispose() {
    if (widget.api == null) _api.close();
    _favorites.dispose();
    _tabIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Free to Game',
    debugShowCheckedModeBanner: false,
    theme: GameFinderTheme.dark,
    initialRoute: '/',
    onGenerateRoute: (settings) {
      if (settings.name == '/') {
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) =>
              AppShell(api: _api, favorites: _favorites, tabIndex: _tabIndex),
        );
      }
      if (settings.name == '/detail' && settings.arguments is int) {
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => DetailPage(
            api: _api,
            gameId: settings.arguments! as int,
            favorites: _favorites,
            tabIndex: _tabIndex,
          ),
        );
      }
      return MaterialPageRoute<void>(
        builder: (_) => const Scaffold(
          body: Center(child: Text('Halaman tidak ditemukan')),
        ),
      );
    },
  );
}
