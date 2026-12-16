import 'package:flutter_test/flutter_test.dart';
import 'package:watchlist_app/data/repositories/fake_watchlist_repository.dart';
import 'package:watchlist_app/data/repositories/watchlist_repository.dart';
import 'package:watchlist_app/models/watchlist_item.dart';
import 'package:watchlist_app/viewmodels/watchlist_viewmodel.dart';

class _ErrorWatchlistRepository implements WatchlistRepository {
  @override
  Future<List<WatchlistItem>> getItems() async =>
      throw Exception('Database error');

  @override
  Future<void> addItem(WatchlistItem item) async =>
      throw Exception('Insert error');

  @override
  Future<void> updateItem(WatchlistItem item) async =>
      throw Exception('Update error');

  @override
  Future<void> deleteItem(String id) async => throw Exception('Delete error');
}

void main() {
  late FakeWatchlistRepository fakeRepository;
  late WatchlistViewModel viewModel;

  setUp(() {
    fakeRepository = FakeWatchlistRepository(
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
    viewModel = WatchlistViewModel(repository: fakeRepository);
  });

  group('fetchWatchlist', () {
    test(
      'berhasil memuat daftar watchlist, mengubah isLoading, dan memberi notifikasi listener',
      () async {
        final loadingStates = <bool>[];
        viewModel.addListener(() {
          loadingStates.add(viewModel.isLoading);
        });

        await viewModel.fetchWatchlist();

        expect(loadingStates, [true, false]);
        expect(viewModel.isLoading, false);
        expect(viewModel.errorMessage, isNull);
        expect(viewModel.hasError, false);
        expect(viewModel.isEmpty, false);
        expect(viewModel.items.length, 1);
        expect(viewModel.items.first.title, 'Twinkling Watermelon');
      },
    );

    test(
      'menampilkan errorMessage saat repository gagal memuat data',
      () async {
        final errorVm = WatchlistViewModel(
          repository: _ErrorWatchlistRepository(),
        );

        await errorVm.fetchWatchlist();

        expect(errorVm.isLoading, false);
        expect(errorVm.hasError, true);
        expect(errorVm.errorMessage, contains('Gagal memuat'));
        expect(errorVm.items, isEmpty);
        expect(errorVm.isEmpty, true);
      },
    );

    test(
      'membersihkan errorMessage lama sebelum status loading aktif kembali',
      () async {
        // Picu error validasi terlebih dahulu
        await viewModel.addWatchlist(
          const WatchlistItem(
            id: 'x',
            title: '',
            type: 'Film',
            genre: 'Sci-Fi',
            status: 'Ingin Ditonton',
          ),
        );
        expect(viewModel.hasError, true);

        String? errorDuringLoading;
        viewModel.addListener(() {
          if (viewModel.isLoading) {
            errorDuringLoading = viewModel.errorMessage;
          }
        });

        await viewModel.fetchWatchlist();

        expect(errorDuringLoading, isNull);
        expect(viewModel.hasError, false);
      },
    );
  });

  group('addWatchlist', () {
    test(
      'berhasil menambahkan item valid dan tersimpan ke repository',
      () async {
        await viewModel.fetchWatchlist();

        const newItem = WatchlistItem(
          id: '2',
          title: 'Interstellar',
          type: 'Film',
          genre: 'Sci-Fi',
          status: 'Ingin Ditonton',
          rating: 5.0,
        );

        final success = await viewModel.addWatchlist(newItem);
        final repoItems = await fakeRepository.getItems();

        expect(success, true);
        expect(viewModel.errorMessage, isNull);
        expect(viewModel.items.length, 2);
        expect(viewModel.items.last.title, 'Interstellar');
        expect(repoItems.length, 2);
        expect(repoItems.last.title, 'Interstellar');
      },
    );

    test('membuat ID unik otomatis jika ID item kosong', () async {
      await viewModel.fetchWatchlist();

      const itemWithoutId = WatchlistItem(
        id: '',
        title: 'Reply 1988',
        type: 'Drama',
        genre: 'Slice of Life',
        status: 'Sedang Ditonton',
      );

      final success = await viewModel.addWatchlist(itemWithoutId);

      expect(success, true);
      expect(viewModel.items.last.id.trim().isNotEmpty, true);
      expect(viewModel.items.last.title, 'Reply 1988');
    });

    test('gagal menambahkan jika judul kosong', () async {
      const invalidItem = WatchlistItem(
        id: '2',
        title: '   ',
        type: 'Film',
        genre: 'Sci-Fi',
        status: 'Ingin Ditonton',
      );

      final success = await viewModel.addWatchlist(invalidItem);

      expect(success, false);
      expect(viewModel.errorMessage, contains('Judul'));
      expect(viewModel.items, isEmpty);
    });

    test('gagal menambahkan jika genre kosong', () async {
      const invalidGenreItem = WatchlistItem(
        id: '2',
        title: 'Inception',
        type: 'Film',
        genre: '   ',
        status: 'Ingin Ditonton',
      );

      final success = await viewModel.addWatchlist(invalidGenreItem);

      expect(success, false);
      expect(viewModel.errorMessage, contains('Genre'));
    });

    test('gagal menambahkan jika tipe tidak valid', () async {
      const invalidTypeItem = WatchlistItem(
        id: '2',
        title: 'Attack on Titan',
        type: 'Anime',
        genre: 'Action',
        status: 'Ingin Ditonton',
      );

      final success = await viewModel.addWatchlist(invalidTypeItem);

      expect(success, false);
      expect(viewModel.errorMessage, contains('Tipe'));
    });

    test('gagal menambahkan jika status tidak valid', () async {
      const invalidStatusItem = WatchlistItem(
        id: '2',
        title: 'Inception',
        type: 'Film',
        genre: 'Sci-Fi',
        status: 'Batal',
      );

      final success = await viewModel.addWatchlist(invalidStatusItem);

      expect(success, false);
      expect(viewModel.errorMessage, contains('Status'));
    });

    test('gagal menambahkan jika rating di luar 0-5', () async {
      const invalidRatingItem = WatchlistItem(
        id: '3',
        title: 'Inception',
        type: 'Film',
        genre: 'Sci-Fi',
        status: 'Selesai',
        rating: 6.5,
      );

      final success = await viewModel.addWatchlist(invalidRatingItem);

      expect(success, false);
      expect(viewModel.errorMessage, contains('Rating'));
    });

    test('mengembalikan false dan set errorMessage jika repository gagal menambah', () async {
      final errorVm = WatchlistViewModel(
        repository: _ErrorWatchlistRepository(),
      );

      const validItem = WatchlistItem(
        id: '2',
        title: 'Interstellar',
        type: 'Film',
        genre: 'Sci-Fi',
        status: 'Ingin Ditonton',
      );

      final success = await errorVm.addWatchlist(validItem);

      expect(success, false);
      expect(errorVm.isLoading, false);
      expect(errorVm.hasError, true);
      expect(errorVm.errorMessage, contains('Gagal menambahkan'));
    });
  });

  group('updateWatchlist & updateStatus', () {
    test(
      'mengubah status item langsung tercermin di daftar items, getById, dan repository',
      () async {
        await viewModel.fetchWatchlist();

        var notifyCount = 0;
        viewModel.addListener(() => notifyCount++);

        final success = await viewModel.updateStatus('1', 'Selesai');
        final repoItems = await fakeRepository.getItems();

        expect(success, true);
        expect(notifyCount, greaterThan(0));
        expect(viewModel.items.first.status, 'Selesai');
        expect(viewModel.getById('1')?.status, 'Selesai');
        expect(repoItems.first.status, 'Selesai');
      },
    );

    test('gagal updateStatus jika id item tidak ditemukan', () async {
      await viewModel.fetchWatchlist();

      final success = await viewModel.updateStatus('999', 'Selesai');

      expect(success, false);
      expect(viewModel.errorMessage, contains('tidak ditemukan'));
    });

    test('gagal updateStatus jika status baru tidak valid', () async {
      await viewModel.fetchWatchlist();

      final success = await viewModel.updateStatus('1', 'Tidak Valid');

      expect(success, false);
      expect(viewModel.errorMessage, contains('Status'));
      expect(viewModel.items.first.status, 'Ingin Ditonton');
    });

    test('gagal updateWatchlist jika ID kosong', () async {
      const itemWithEmptyId = WatchlistItem(
        id: '  ',
        title: 'Interstellar',
        type: 'Film',
        genre: 'Sci-Fi',
        status: 'Selesai',
      );

      final success = await viewModel.updateWatchlist(itemWithEmptyId);

      expect(success, false);
      expect(viewModel.errorMessage, contains('ID'));
    });

    test('mengembalikan false dan set errorMessage jika repository gagal memperbarui', () async {
      final errorVm = WatchlistViewModel(
        repository: _ErrorWatchlistRepository(),
      );

      const updatedItem = WatchlistItem(
        id: '1',
        title: 'Twinkling Watermelon',
        type: 'Drama',
        genre: 'Fantasy Drama',
        status: 'Selesai',
      );

      final success = await errorVm.updateWatchlist(updatedItem);

      expect(success, false);
      expect(errorVm.isLoading, false);
      expect(errorVm.hasError, true);
      expect(errorVm.errorMessage, contains('Gagal memperbarui'));
    });
  });

  group('deleteWatchlist', () {
    test(
      'berhasil menghapus item dari ViewModel dan repository serta isEmpty menjadi true',
      () async {
        await viewModel.fetchWatchlist();

        final success = await viewModel.deleteWatchlist('1');
        final repoItems = await fakeRepository.getItems();

        expect(success, true);
        expect(viewModel.items, isEmpty);
        expect(viewModel.isEmpty, true);
        expect(repoItems, isEmpty);
      },
    );

    test('gagal menghapus jika ID kosong', () async {
      final success = await viewModel.deleteWatchlist('   ');

      expect(success, false);
      expect(viewModel.errorMessage, contains('ID'));
    });

    test('mengembalikan false dan set errorMessage jika repository gagal menghapus', () async {
      final errorVm = WatchlistViewModel(
        repository: _ErrorWatchlistRepository(),
      );

      final success = await errorVm.deleteWatchlist('1');

      expect(success, false);
      expect(errorVm.isLoading, false);
      expect(errorVm.hasError, true);
      expect(errorVm.errorMessage, contains('Gagal menghapus'));
    });
  });

  group('clearError', () {
    test('menghapus errorMessage dan memanggil notifyListeners', () async {
      await viewModel.deleteWatchlist('');
      expect(viewModel.hasError, true);

      var notified = false;
      viewModel.addListener(() => notified = true);

      viewModel.clearError();

      expect(viewModel.hasError, false);
      expect(viewModel.errorMessage, isNull);
      expect(notified, true);
    });
  });
}
