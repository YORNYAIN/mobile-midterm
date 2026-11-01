import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../providers/giveaway_provider.dart';
import '../widgets/giveaway_card.dart';

class GamesScreen extends ConsumerWidget {
  const GamesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final giveaways = ref.watch(giveawayProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Game Giveaways',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(giveawayProvider);
            },
          ),
        ],
      ),
      body: giveaways.when(
        loading: () => Skeletonizer(
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: 6,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.68,
            ),
            itemBuilder: (context, index) => Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(
                    flex: 5,
                    child: Bone(width: double.infinity),
                  ),
                  Expanded(
                    flex: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('A game title', style: Theme.of(context).textTheme.titleSmall),
                          const Spacer(),
                          Text('PC, Steam', style: Theme.of(context).textTheme.bodySmall),
                          const SizedBox(height: 6),
                          const Text('Worth \$20'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        error: (error, stack) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 12),
              Text('Something went wrong:\n$error'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  ref.invalidate(giveawayProvider);
                },
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
        data: (games) {
          if (games.isEmpty) {
            return const Center(
              child: Text('No giveaways available'),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(giveawayProvider);
              await ref.read(giveawayProvider.future);
            },
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: games.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.68,
              ),
              itemBuilder: (context, index) {
                return GiveawayCard(
                  giveaway: games[index],
                );
              },
            ),
          );
        },
      ),
    );
  }
}
