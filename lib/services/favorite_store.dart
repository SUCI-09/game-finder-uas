import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:game_finder/model/game.dart';

/// Menyimpan game favorit pada perangkat dan membagikan perubahan ke halaman.
class FavoriteStore extends ChangeNotifier {
  static const _storageKey = 'game_finder_favorites_v1';

  List<Game> _games = [];
  bool _loaded = false;
  bool _recoveredCorruptData = false;
  Future<void>? _loading;

  List<Game> get games => List.unmodifiable(_games);
  bool get isLoaded => _loaded;
  bool get recoveredCorruptData => _recoveredCorruptData;

  bool contains(int gameId) => _games.any((game) => game.id == gameId);

  Future<void> load() {
    if (_loaded) return Future.value();
    return _loading ??= _loadFromStorage();
  }

  Future<void> _loadFromStorage() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = preferences.getString(_storageKey);
      if (saved != null && saved.isNotEmpty) {
        try {
          final decoded = jsonDecode(saved);
          if (decoded is! List) {
            throw const FormatException('Data favorit bukan sebuah daftar.');
          }

          final restoredGames = <Game>[];
          var invalidItems = 0;
          for (final item in decoded) {
            try {
              if (item is! Map) {
                throw const FormatException('Data game bukan objek JSON.');
              }
              restoredGames.add(Game.fromJson(Map<String, dynamic>.from(item)));
            } catch (_) {
              // Pertahankan entri valid dan abaikan hanya entri yang rusak.
              invalidItems++;
            }
          }
          _games = restoredGames;
          _recoveredCorruptData = invalidItems > 0;
        } on FormatException {
          // JSON keseluruhan tidak dapat dipulihkan, jadi bersihkan nilai rusak.
          await preferences.remove(_storageKey);
          _games = [];
          _recoveredCorruptData = true;
        }
      }
      _loaded = true;
      notifyListeners();
    } catch (_) {
      // Allow the UI's retry action to attempt loading again.
      _loading = null;
      rethrow;
    }
  }

  Future<bool> toggle(Game game) async {
    await load();
    final next = List<Game>.from(_games);
    final index = next.indexWhere((item) => item.id == game.id);
    final isFavorite = index < 0;
    if (index >= 0) {
      next.removeAt(index);
    } else {
      next.insert(0, game);
    }

    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _storageKey,
      jsonEncode(next.map((item) => item.toJson()).toList()),
    );
    if (!saved) throw StateError('Favorit gagal disimpan pada perangkat.');

    _games = next;
    notifyListeners();
    return isFavorite;
  }
}
