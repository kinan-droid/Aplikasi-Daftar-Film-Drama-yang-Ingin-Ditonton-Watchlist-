import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/watchlist_item.dart';
import '../../viewmodels/watchlist_viewmodel.dart';
import 'add_edit_movie_screen.dart';

class MovieDetailScreen extends StatefulWidget {
  final WatchlistItem item;

  const MovieDetailScreen({super.key, required this.item});

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  late WatchlistItem _item;

  @override
  void initState() {
    super.initState();
    _item = widget.item;
  }

  Future<void> _editMovie() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddEditMovieScreen(item: _item)),
    );

    if (!mounted) return;

    final updatedItem = context.read<WatchlistViewModel>().getById(_item.id);

    if (updatedItem != null) {
      setState(() {
        _item = updatedItem;
      });
    }
  }

  Future<void> _deleteMovie() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF1F2937),
        title: const Text(
          'Hapus Watchlist?',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Apakah kamu yakin ingin menghapus "${_item.title}"?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);

    await context.read<WatchlistViewModel>().deleteWatchlist(_item.id);

    if (!mounted) return;

    Navigator.pop(context);

    messenger.showSnackBar(
      const SnackBar(
        content: Text('Film/drama berhasil dihapus!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111827),
      appBar: AppBar(
        backgroundColor: const Color(0xFF111827),
        foregroundColor: Colors.white,
        title: const Text('Detail Film & Drama'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 250,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF374151),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.movie,
                size: 80,
                color: Color(0xFFA78BFA),
              ),
            ),
            const SizedBox(height: 24),

            Text(
              _item.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [_buildTag(_item.type), _buildTag(_item.genre)],
            ),
            const SizedBox(height: 24),

            const Text(
              'Status',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 6),
            _buildInfo(_item.status),

            const SizedBox(height: 20),
            const Text(
              'Rating',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 6),
            _buildInfo(
              _item.rating == null
                  ? 'Belum diberi rating'
                  : '${_item.rating}/5',
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _editMovie,
                icon: const Icon(Icons.edit),
                label: const Text('Edit Watchlist'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFA78BFA),
                  side: const BorderSide(color: Color(0xFFA78BFA)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _deleteMovie,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Hapus Watchlist'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFA78BFA).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Color(0xFFA78BFA), fontSize: 12),
      ),
    );
  }

  Widget _buildInfo(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
