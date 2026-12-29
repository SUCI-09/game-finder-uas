import 'package:flutter/material.dart';

import '../model/game.dart';
import 'favorite_button.dart';
import 'game_finder_theme.dart';
import 'shared.dart';
import '../services/favorite_store.dart';

class BrandHeader extends StatelessWidget {
  final VoidCallback onFavoriteTap;
  final VoidCallback? onBack;
  const BrandHeader({super.key, required this.onFavoriteTap, this.onBack});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
    child: Row(
      children: [
        if (onBack != null) ...[
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
            tooltip: 'Kembali',
          ),
          const SizedBox(width: 4),
        ],
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            gradient: const LinearGradient(
              colors: [GameFinderTheme.violet, GameFinderTheme.cyan],
            ),
          ),
          child: const Icon(Icons.sports_esports_rounded, color: Colors.white),
        ),
        const SizedBox(width: 11),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Free to Game',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              Text(
                'Gratis di PC & browser',
                style: TextStyle(color: GameFinderTheme.muted, fontSize: 12),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          onPressed: onFavoriteTap,
          tooltip: 'Game favorit',
          icon: const Icon(Icons.favorite_rounded, color: GameFinderTheme.pink),
        ),
      ],
    ),
  );
}

class AppBottomBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  const AppBottomBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) => NavigationBar(
    selectedIndex: selectedIndex,
    onDestinationSelected: onSelected,
    backgroundColor: GameFinderTheme.surface,
    indicatorColor: GameFinderTheme.violet.withValues(alpha: .28),
    destinations: const [
      NavigationDestination(
        icon: Text('🏠', style: TextStyle(fontSize: 20)),
        label: 'Beranda',
      ),
      NavigationDestination(
        icon: Text('🎯', style: TextStyle(fontSize: 20)),
        label: 'Jelajahi',
      ),
      NavigationDestination(
        icon: Text('💖', style: TextStyle(fontSize: 20)),
        label: 'Favorit',
      ),
    ],
  );
}

class PageTitle extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? trailing;
  const PageTitle(this.title, this.subtitle, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(color: GameFinderTheme.muted),
              ),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    ),
  );
}

class SectionHeading extends StatelessWidget {
  final String title;
  final VoidCallback? onAction;
  final String actionLabel;
  const SectionHeading(
    this.title, {
    super.key,
    this.onAction,
    this.actionLabel = 'Lihat semua',
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
    child: Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        if (onAction != null)
          TextButton(
            onPressed: onAction,
            child: Text(
              actionLabel,
              style: const TextStyle(color: GameFinderTheme.cyan),
            ),
          ),
      ],
    ),
  );
}

class FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? emoji;
  const FilterPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.emoji,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ChoiceChip(
      label: Text('${emoji == null ? '' : '$emoji  '}$label'),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      labelStyle: TextStyle(
        color: selected ? Colors.white : GameFinderTheme.muted,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide(
        color: selected ? GameFinderTheme.violet : GameFinderTheme.border,
      ),
    ),
  );
}

class GameListTile extends StatelessWidget {
  final Game game;
  final FavoriteStore favorites;
  final VoidCallback onTap;
  const GameListTile({
    super.key,
    required this.game,
    required this.favorites,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(11),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: SizedBox(
                width: 76,
                height: 76,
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
                    '${game.genre}  •  ${game.publisher.isEmpty ? game.platform : game.publisher}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: GameFinderTheme.muted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    game.shortDescription,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: GameFinderTheme.muted,
                      fontSize: 12,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            FavoriteButton(game: game, favorites: favorites, compact: true),
          ],
        ),
      ),
    ),
  );
}

class SquareGameImage extends StatelessWidget {
  final String url;
  const SquareGameImage(this.url, {super.key});
  @override
  Widget build(BuildContext context) => Image.network(
    url,
    fit: BoxFit.cover,
    errorBuilder: (_, error, stack) => const ColoredBox(
      color: GameFinderTheme.surfaceRaised,
      child: Center(
        child: Icon(
          Icons.sports_esports_rounded,
          color: GameFinderTheme.cyan,
          size: 30,
        ),
      ),
    ),
    loadingBuilder: (_, child, progress) => progress == null
        ? child
        : const ColoredBox(
            color: GameFinderTheme.surfaceRaised,
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          ),
  );
}

class GameHeroImage extends StatelessWidget {
  final String url;
  const GameHeroImage(this.url, {super.key});
  @override
  Widget build(BuildContext context) =>
      ClipRRect(borderRadius: BorderRadius.circular(18), child: GameImage(url));
}
