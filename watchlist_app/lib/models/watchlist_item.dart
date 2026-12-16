import 'dart:convert';

class WatchlistItem {
  final String id;
  final String title;
  final String type; // contoh: 'Film' atau 'Drama'
  final String genre;
  final String status; // contoh: 'Ingin Ditonton', 'Sedang Ditonton', 'Selesai'
  final double? rating;

  const WatchlistItem({
    required this.id,
    required this.title,
    required this.type,
    required this.genre,
    required this.status,
    this.rating,
  });

  WatchlistItem copyWith({
    String? id,
    String? title,
    String? type,
    String? genre,
    String? status,
    double? rating,
  }) {
    return WatchlistItem(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      genre: genre ?? this.genre,
      status: status ?? this.status,
      rating: rating ?? this.rating,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'type': type,
      'genre': genre,
      'status': status,
      'rating': rating,
    };
  }

  factory WatchlistItem.fromMap(Map<String, dynamic> map) {
    return WatchlistItem(
      id: map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      type: map['type']?.toString() ?? 'Film',
      genre: map['genre']?.toString() ?? '',
      status: map['status']?.toString() ?? 'Ingin Ditonton',
      rating: map['rating'] == null ? null : (map['rating'] as num).toDouble(),
    );
  }

  String toJson() => jsonEncode(toMap());

  factory WatchlistItem.fromJson(String source) =>
      WatchlistItem.fromMap(jsonDecode(source) as Map<String, dynamic>);
}