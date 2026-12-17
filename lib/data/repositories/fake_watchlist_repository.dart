import '../../models/watchlist_item.dart';
import 'watchlist_repository.dart';

class FakeWatchlistRepository implements WatchlistRepository {
  final List<WatchlistItem> _items;

  FakeWatchlistRepository({List<WatchlistItem>? initialItems})
      : _items = initialItems ??
            [
              const WatchlistItem(
                id: '1',
                title: 'Twinkling Watermelon',
                type: 'Drama',
                genre: 'Fantasy Drama',
                status: 'Ingin Ditonton',
                rating: 4.8,
              ),
              const WatchlistItem(
                id: '2',
                title: 'Dune: Part Two',
                type: 'Film',
                genre: 'Sci-Fi',
                status: 'Selesai',
                rating: 4.9,
              ),
            ];

  @override
  Future<List<WatchlistItem>> getItems() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return List<WatchlistItem>.from(_items);
  }

  @override
  Future<void> addItem(WatchlistItem item) async {
    await Future.delayed(const Duration(milliseconds: 150));
    _items.add(item);
  }

  @override
  Future<void> updateItem(WatchlistItem item) async {
    await Future.delayed(const Duration(milliseconds: 150));
    final index = _items.indexWhere((element) => element.id == item.id);
    if (index != -1) {
      _items[index] = item;
    }
  }

  @override
  Future<void> deleteItem(String id) async {
    await Future.delayed(const Duration(milliseconds: 150));
    _items.removeWhere((element) => element.id == id);
  }
}