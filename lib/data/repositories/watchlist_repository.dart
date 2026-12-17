import '../../models/watchlist_item.dart';

abstract class WatchlistRepository {
  Future<List<WatchlistItem>> getItems();
  Future<void> addItem(WatchlistItem item);
  Future<void> updateItem(WatchlistItem item);
  Future<void> deleteItem(String id);
}