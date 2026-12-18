import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../entities/feed_item.dart';
import '../repositories/feed_repository.dart';

// Sıralama modu state provider
final feedSortProvider = StateProvider<FeedSortMode>((ref) => FeedSortMode.newest);

final feedRepositoryProvider = Provider<FeedRepository>((ref) {
  return FeedRepository();
});

final feedProvider = FutureProvider.autoDispose<List<FeedItem>>((ref) async {
  final repository = ref.watch(feedRepositoryProvider);
  final sort = ref.watch(feedSortProvider);
  return repository.getFeedItems(sort: sort);
});
