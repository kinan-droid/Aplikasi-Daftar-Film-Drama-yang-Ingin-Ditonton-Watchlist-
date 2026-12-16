import '../../models/watchlist_item.dart';
import '../datasources/watchlist_local_datasource.dart';
import 'watchlist_repository.dart';

class SqfliteWatchlistRepository implements WatchlistRepository {
  final WatchlistLocalDataSource _localDataSource;

  SqfliteWatchlistRepository({WatchlistLocalDataSource? localDataSource})
      : _localDataSource = localDataSource ?? WatchlistLocalDataSource();

  @override
  Future<List<WatchlistItem>> getItems() {
    return _localDataSource.getItems();
  }

  @override
  Future<void> addItem(WatchlistItem item) {
    return _localDataSource.insertItem(item);
  }

  @override
  Future<void> updateItem(WatchlistItem item) {
    return _localDataSource.updateItem(item);
  }

  @override
  Future<void> deleteItem(String id) {
    return _localDataSource.deleteItem(id);
  }
}
