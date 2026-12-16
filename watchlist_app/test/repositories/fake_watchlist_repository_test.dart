import 'package:flutter_test/flutter_test.dart';
import 'package:watchlist_app/data/repositories/fake_watchlist_repository.dart';
import 'package:watchlist_app/models/watchlist_item.dart';

void main() {
  late FakeWatchlistRepository repository;

  setUp(() {
    repository = FakeWatchlistRepository(
      initialItems: [
        const WatchlistItem(
          id: '1',
          title: 'Twinkling Watermelon',
          type: 'Drama',
          genre: 'Fantasy Drama',
          status: 'Ingin Ditonton',
          rating: 4.8,
        ),
      ],
    );
  });

  test('getItems mengembalikan daftar watchlist awal', () async {
    final items = await repository.getItems();
    expect(items.length, 1);
    expect(items.first.title, 'Twinkling Watermelon');
  });

  test('addItem menambahkan item baru ke daftar', () async {
    const newItem = WatchlistItem(
      id: '2',
      title: 'Dune: Part Two',
      type: 'Film',
      genre: 'Sci-Fi',
      status: 'Selesai',
      rating: 4.9,
    );

    await repository.addItem(newItem);
    final items = await repository.getItems();

    expect(items.length, 2);
    expect(items.last.title, 'Dune: Part Two');
  });

  test('updateItem mengubah data item berdasarkan id', () async {
    const updated = WatchlistItem(
      id: '1',
      title: 'Twinkling Watermelon',
      type: 'Drama',
      genre: 'Fantasy Drama',
      status: 'Selesai',
      rating: 5.0,
    );

    await repository.updateItem(updated);
    final items = await repository.getItems();

    expect(items.first.status, 'Selesai');
    expect(items.first.rating, 5.0);
  });

  test('deleteItem menghapus item berdasarkan id', () async {
    await repository.deleteItem('1');
    final items = await repository.getItems();

    expect(items, isEmpty);
  });
}