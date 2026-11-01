import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../models/giveaway.dart';
import '../providers/giveaway_provider.dart';
import 'setting_screen.dart';
import 'detail_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [const GamesScreen(), const SettingsScreen()];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.sports_esports_outlined), selectedIcon: Icon(Icons.sports_esports), label: 'Games'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}

class GamesScreen extends ConsumerStatefulWidget {
  const GamesScreen({super.key});

  @override
  ConsumerState<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends ConsumerState<GamesScreen> {
  String selectedCategory = 'All';
  String searchQuery = '';

  final categories = [
    'All',
    'PC',
    'Steam',
    'PlayStation',
    'Xbox',
  ];

  @override
  Widget build(BuildContext context) {
    final asyncGames = ref.watch(giveawayProvider);
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: asyncGames.when(
          loading: () => _loadingSkeleton(context),
          error: (error, stack) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off, size: 45),
                const SizedBox(height: 12),
                const Text('Unable to load giveaways'),
                TextButton(
                  onPressed: () => ref.invalidate(giveawayProvider),
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
          data: (games) {
            final filtered = games.where((game) {
              final matchesSearch = game.title
                  .toLowerCase()
                  .contains(searchQuery.toLowerCase());

              final matchesCategory =
                  selectedCategory == 'All' ||
                  game.platforms.toLowerCase().contains(
                    selectedCategory.toLowerCase(),
                  );

              return matchesSearch && matchesCategory;
            }).toList();

            final featured = games.isNotEmpty ? games.first : null;

            return RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(giveawayProvider);
                await ref.read(giveawayProvider.future);
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'GAMEVAULT',
                              style: TextStyle(
                                color: color,
                                fontSize: 12,
                                letterSpacing: 3,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Discover games.',
                              style: theme.textTheme.headlineMedium
                                  ?.copyWith(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              'Claim rewards. Play more.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.55),
                              ),
                            ),
                          ],
                        ),
                      ),
                      CircleAvatar(
                        radius: 25,
                        backgroundColor: color.withValues(alpha: 0.15),
                        child: Icon(
                          Icons.sports_esports,
                          color: color,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  TextField(
                    onChanged: (value) {
                      setState(() => searchQuery = value);
                    },
                    decoration: InputDecoration(
                      hintText: 'Search games...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: const Icon(Icons.tune),
                      filled: true,
                      fillColor: theme.colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.55),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 26),

                  if (featured != null) ...[
                    _sectionHeader(
                      context,
                      'Featured giveaway',
                      'HOT',
                    ),
                    const SizedBox(height: 14),
                    _featuredCard(context, featured),
                    const SizedBox(height: 28),
                  ],

                  _sectionHeader(
                    context,
                    'Latest giveaways',
                    '${filtered.length} GAMES',
                  ),

                  const SizedBox(height: 16),

                  SizedBox(
                    height: 42,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(width: 9),
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        final selected =
                            selectedCategory == category;

                        return ChoiceChip(
                          label: Text(category),
                          selected: selected,
                          onSelected: (_) {
                            setState(() {
                              selectedCategory = category;
                            });
                          },
                          showCheckmark: false,
                          selectedColor: color,
                          labelStyle: TextStyle(
                            color: selected
                                ? theme.colorScheme.onPrimary
                                : theme.colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                          backgroundColor:
                              theme.colorScheme.surfaceContainerHighest,
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 18),

                  if (filtered.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(
                        child: Text('No games found'),
                      ),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filtered.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 13,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.69,
                      ),
                      itemBuilder: (context, index) {
                        return _gameCard(context, filtered[index]);
                      },
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _loadingSkeleton(BuildContext context) {
    final theme = Theme.of(context);
    return Skeletonizer(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('GAMEVAULT', style: theme.textTheme.labelSmall),
                    const SizedBox(height: 8),
                    Text('Discover games.', style: theme.textTheme.headlineMedium),
                    Text('Claim rewards. Play more.', style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              const CircleAvatar(radius: 25, child: Icon(Icons.sports_esports)),
            ],
          ),
          const SizedBox(height: 24),
          const TextField(decoration: InputDecoration(hintText: 'Search games...')),
          const SizedBox(height: 26),
          Text('Featured giveaway', style: theme.textTheme.titleLarge),
          const SizedBox(height: 14),
          Container(
            height: 245,
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(22),
            ),
            padding: const EdgeInsets.all(18),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('FEATURED'),
                Spacer(),
                Text('A great game giveaway'),
                Text('PC • Steam'),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Text('Latest giveaways', style: theme.textTheme.titleLarge),
          const SizedBox(height: 16),
          const Wrap(spacing: 9, children: [
            Chip(label: Text('All')),
            Chip(label: Text('PC')),
            Chip(label: Text('Steam')),
            Chip(label: Text('PlayStation')),
          ]),
          const SizedBox(height: 18),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 4,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 13,
              mainAxisSpacing: 16,
              childAspectRatio: 0.69,
            ),
            itemBuilder: (context, index) => Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(18),
              ),
              padding: const EdgeInsets.all(12),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Bone(width: double.infinity)),
                  SizedBox(height: 10),
                  Text('A game title'),
                  Spacer(),
                  Text('PC, Steam'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(
    BuildContext context,
    String title,
    String trailing,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        Text(
          trailing,
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  Widget _featuredCard(BuildContext context, Giveaway game) {
    final color = Theme.of(context).colorScheme.primary;

    return GestureDetector(
      onTap: () => _openDetail(context, game),
      child: Container(
        height: 245,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          image: DecorationImage(
            image: NetworkImage(game.image.isNotEmpty
                ? game.image
                : game.thumbnail),
            fit: BoxFit.cover,
            onError: (_, __) {},
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Color(0xEE080914),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: _badge('FEATURED', color),
              ),
              const Spacer(),
              _badge('FREE GIVEAWAY', Colors.green),
              const SizedBox(height: 9),
              Text(
                game.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.devices,
                    color: Colors.white70,
                    size: 15,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      game.platforms,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _gameCard(BuildContext context, Giveaway game) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;

    return GestureDetector(
      onTap: () => _openDetail(context, game),
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: theme.dividerColor.withValues(alpha: 0.12),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 6,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    game.thumbnail,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: const Icon(Icons.gamepad, size: 40),
                    ),
                  ),
                  Positioned(
                    top: 9,
                    left: 9,
                    child: _badge('FREE', Colors.green),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.all(11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      game.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      game.platforms,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.55),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Icon(
                          Icons.card_giftcard,
                          size: 15,
                          color: color,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            game.worth,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: color,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.arrow_outward,
                          size: 15,
                          color: color,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.7,
        ),
      ),
    );
  }

  void _openDetail(BuildContext context, Giveaway game) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailScreen(giveaway: game),
      ),
    );
  }
}
