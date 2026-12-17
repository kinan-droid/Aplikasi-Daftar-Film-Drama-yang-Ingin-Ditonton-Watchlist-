import 'package:flutter/foundation.dart';

import '../data/repositories/watchlist_repository.dart';
import '../models/watchlist_item.dart';

class WatchlistViewModel extends ChangeNotifier {
  final WatchlistRepository _repository;

  WatchlistViewModel({required this._repository});

  static const List<String> allowedTypes = ['Film', 'Drama'];
  static const List<String> allowedStatuses = [
    'Ingin Ditonton',
    'Sedang Ditonton',
    'Selesai',
  ];

  List<WatchlistItem> _items = [];
  bool _isLoading = false;
  String? _errorMessage;
  int _idCounter = 0;

  // --- State Getters ---
  List<WatchlistItem> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;
  bool get isEmpty => !_isLoading && _items.isEmpty;

  /// Mengambil satu item berdasarkan id (berguna untuk halaman Detail agar selalu sinkron)
  WatchlistItem? getById(String id) {
    try {
      return _items.firstWhere((item) => item.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Memuat seluruh data watchlist dari repository
  Future<void> fetchWatchlist() async {
    _errorMessage = null;
    _setLoading(true);

    try {
      final result = await _repository.getItems();
      _items = result;
    } catch (e) {
      _errorMessage = 'Gagal memuat daftar watchlist: $e';
    } finally {
      _setLoading(false);
    }
  }

  /// Menambahkan film/drama baru dengan validasi input
  Future<bool> addWatchlist(WatchlistItem item) async {
    final validationError = _validateItem(item);
    if (validationError != null) {
      _errorMessage = validationError;
      notifyListeners();
      return false;
    }

    _errorMessage = null;
    _setLoading(true);

    try {
      // Jika id kosong dari form, buatkan id unik berbasis timestamp + counter
      final itemToSave = item.id.trim().isEmpty
          ? item.copyWith(
              id: '${DateTime.now().microsecondsSinceEpoch}_${_idCounter++}',
            )
          : item;

      await _repository.addItem(itemToSave);
      _items = [..._items, itemToSave];
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambahkan item: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Memperbarui data film/drama (juga menjaga sinkronisasi Halaman Detail & Daftar)
  Future<bool> updateWatchlist(WatchlistItem item) async {
    if (item.id.trim().isEmpty) {
      _errorMessage = 'ID item tidak valid.';
      notifyListeners();
      return false;
    }

    final validationError = _validateItem(item);
    if (validationError != null) {
      _errorMessage = validationError;
      notifyListeners();
      return false;
    }

    _errorMessage = null;
    _setLoading(true);

    try {
      await _repository.updateItem(item);
      final index = _items.indexWhere((element) => element.id == item.id);
      if (index != -1) {
        final updatedList = List<WatchlistItem>.from(_items);
        updatedList[index] = item;
        _items = updatedList;
      } else {
        _items = await _repository.getItems();
      }
      return true;
    } catch (e) {
      _errorMessage = 'Gagal memperbarui item: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Shortcut untuk mengubah status tontonan (misal tombol "Tandai Selesai" di Halaman Detail)
  Future<bool> updateStatus(String id, String newStatus) async {
    final existing = getById(id);
    if (existing == null) {
      _errorMessage = 'Item tidak ditemukan.';
      notifyListeners();
      return false;
    }
    return updateWatchlist(existing.copyWith(status: newStatus));
  }

  /// Menghapus film/drama berdasarkan id
  Future<bool> deleteWatchlist(String id) async {
    if (id.trim().isEmpty) {
      _errorMessage = 'ID item tidak valid.';
      notifyListeners();
      return false;
    }

    _errorMessage = null;
    _setLoading(true);

    try {
      await _repository.deleteItem(id);
      _items = _items.where((item) => item.id != id).toList();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus item: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Menghapus pesan error setelah ditampilkan di UI
  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  // --- Validasi Logika Bisnis ---
  String? _validateItem(WatchlistItem item) {
    if (item.title.trim().isEmpty) {
      return 'Judul film/drama tidak boleh kosong.';
    }
    if (item.genre.trim().isEmpty) {
      return 'Genre tidak boleh kosong.';
    }
    if (!allowedTypes.contains(item.type)) {
      return 'Tipe harus salah satu dari: ${allowedTypes.join(', ')}.';
    }
    if (!allowedStatuses.contains(item.status)) {
      return 'Status tidak valid.';
    }
    if (item.rating != null && (item.rating! < 0.0 || item.rating! > 5.0)) {
      return 'Rating harus berada di antara 0 sampai 5.';
    }
    return null;
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}