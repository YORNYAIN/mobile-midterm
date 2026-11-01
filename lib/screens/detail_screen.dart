import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/giveaway.dart';

class DetailScreen extends StatelessWidget {
  final Giveaway giveaway;

  const DetailScreen({
    super.key,
    required this.giveaway,
  });

  Future<void> openGiveaway() async {
    final uri = Uri.tryParse(giveaway.giveawayUrl);

    if (uri != null &&
        uri.scheme == 'https' &&
        uri.host == 'www.gamerpower.com') {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                giveaway.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              background: Image.network(
                giveaway.image,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Center(
                  child: Icon(Icons.sports_esports, size: 64),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    giveaway.title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _tag(context, giveaway.type),
                      _tag(context, giveaway.platforms),
                      _tag(context, giveaway.worth),
                    ],
                  ),

                  const SizedBox(height: 24),

                  _heading(context, 'Description'),
                  const SizedBox(height: 8),
                  Text(giveaway.description),

                  const SizedBox(height: 24),

                  _heading(context, 'Giveaway Information'),
                  const SizedBox(height: 12),

                  _infoRow(
                    context,
                    Icons.calendar_today,
                    'End Date',
                    giveaway.endDate,
                  ),
                  _infoRow(
                    context,
                    Icons.people_outline,
                    'Status',
                    giveaway.status,
                  ),
                  _infoRow(
                    context,
                    Icons.devices,
                    'Platform',
                    giveaway.platforms,
                  ),
                  _infoRow(
                    context,
                    Icons.attach_money,
                    'Worth',
                    giveaway.worth,
                  ),

                  const SizedBox(height: 24),

                  _heading(context, 'How to Claim'),
                  const SizedBox(height: 8),
                  Text(giveaway.instructions),

                  const SizedBox(height: 30),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: openGiveaway,
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Get Giveaway'),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _heading(BuildContext context, String text) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
    );
  }

  Widget _tag(BuildContext context, String text) {
    return Chip(
      label: Text(text),
      backgroundColor:
          Theme.of(context).colorScheme.secondaryContainer,
    );
  }

  Widget _infoRow(
    BuildContext context,
    IconData icon,
    String title,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 12),
          Text(
            '$title:',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}