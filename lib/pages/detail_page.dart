import 'package:flutter/material.dart';

import '../model/game.dart';
import '../services/favorite_store.dart';
import '../services/game_api.dart';
import '../widgets/favorite_button.dart';
import '../widgets/game_finder_theme.dart';
import '../widgets/redesign_components.dart';
import '../widgets/shared.dart';

class DetailPage extends StatefulWidget {
  final GameApi api;
  final int gameId;
  final FavoriteStore favorites;
  final ValueNotifier<int> tabIndex;
  const DetailPage({
    super.key,
    required this.api,
    required this.gameId,
    required this.favorites,
    required this.tabIndex,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late Future<GameDetail> _detail;

  @override
  void initState() {
    super.initState();
    _detail = widget.api.fetchDetail(widget.gameId);
  }

  void _retry() =>
      setState(() => _detail = widget.api.fetchDetail(widget.gameId));

  void _selectTab(int index) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    widget.tabIndex.value = index;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          BrandHeader(
            onFavoriteTap: () => _selectTab(2),
            onBack: () => Navigator.maybePop(context),
          ),
          Expanded(
            child: FutureBuilder<GameDetail>(
              future: _detail,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return StatusPanel(
                    message: snapshot.error.toString(),
                    retry: _retry,
                  );
                }
                final detail = snapshot.data;
                if (detail == null) {
                  return StatusPanel(
                    message: 'Detail game tidak tersedia.',
                    retry: _retry,
                  );
                }
                return _detailContent(detail);
              },
            ),
          ),
        ],
      ),
    ),
    bottomNavigationBar: ValueListenableBuilder<int>(
      valueListenable: widget.tabIndex,
      builder: (context, tab, _) =>
          AppBottomBar(selectedIndex: tab, onSelected: _selectTab),
    ),
  );

  Widget _detailContent(GameDetail detail) {
    final game = detail.game;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GameHeroImage(game.thumbnail),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  game.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              FavoriteButton(game: game, favorites: widget.favorites),
            ],
          ),
          Text(
            '${game.developer.isEmpty ? 'Developer belum tersedia' : game.developer}  ·  Rilis ${_formatDate(game.releaseDate)}',
            style: const TextStyle(color: GameFinderTheme.muted),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _tag('🎮 ${game.platform}'),
              _tag('🏷️ ${game.genre}'),
              if (detail.status.isNotEmpty) _tag(detail.status),
            ],
          ),
          const SizedBox(height: 18),
          _facts(game),
          const SizedBox(height: 22),
          Text('Tentang game', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            detail.description.isEmpty
                ? game.shortDescription
                : detail.description,
            style: const TextStyle(color: GameFinderTheme.muted, height: 1.55),
          ),
          const SizedBox(height: 22),
          Text(
            'Kebutuhan sistem minimum',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          if (detail.requirements.isEmpty)
            const Text(
              'Informasi kebutuhan sistem tidak tersedia.',
              style: TextStyle(color: GameFinderTheme.muted),
            )
          else
            ...detail.requirements.entries.map(
              (entry) => _info(_label(entry.key), entry.value),
            ),
          const SizedBox(height: 22),
          Text('Screenshot', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          if (detail.screenshots.isEmpty)
            const Text(
              'Screenshot belum tersedia.',
              style: TextStyle(color: GameFinderTheme.muted),
            )
          else
            SizedBox(
              height: 150,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: detail.screenshots.length,
                separatorBuilder: (_, index) => const SizedBox(width: 10),
                itemBuilder: (context, index) => SizedBox(
                  width: 250,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: GameImage(detail.screenshots[index]),
                  ),
                ),
              ),
            ),
          if (game.gameUrl.isNotEmpty) ...[
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => openWebsite(context, game.gameUrl),
                icon: const Icon(Icons.open_in_new_rounded),
                label: const Text('Buka halaman game dari FreeToGame'),
              ),
            ),
          ],
          const SizedBox(height: 12),
          const Center(child: SourceCredit()),
        ],
      ),
    );
  }

  Widget _facts(Game game) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: GameFinderTheme.surface,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: GameFinderTheme.border),
    ),
    child: Row(
      children: [
        _fact('Genre', game.genre),
        _fact('Platform', game.platform),
        _fact('Publisher', game.publisher.isEmpty ? '—' : game.publisher),
      ],
    ),
  );

  Widget _fact(String label, String value) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: Colors.white,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: GameFinderTheme.muted, fontSize: 11),
        ),
      ],
    ),
  );

  Widget _tag(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: GameFinderTheme.surfaceRaised,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: GameFinderTheme.border),
    ),
    child: Text(
      text,
      style: const TextStyle(color: GameFinderTheme.muted, fontSize: 12),
    ),
  );

  Widget _info(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Text(
      '$label: ${value.isEmpty ? 'Tidak tersedia' : value}',
      style: const TextStyle(color: GameFinderTheme.muted),
    ),
  );

  String _formatDate(String value) {
    final date = DateTime.tryParse(value);
    if (date == null) return 'belum tersedia';
    return '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}';
  }

  String _label(String key) =>
      const {
        'os': 'Sistem operasi',
        'processor': 'Prosesor',
        'memory': 'RAM',
        'graphics': 'Grafis',
        'storage': 'Penyimpanan',
      }[key] ??
      key;
}
