import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/giveaway.dart';
import '../services/giveaway_service.dart';

final giveawayServiceProvider = Provider(
  (ref) => GiveawayService(),
);

final giveawayProvider =
    FutureProvider<List<Giveaway>>((ref) async {
  final service = ref.watch(giveawayServiceProvider);
  return service.fetchGiveaways();
});