import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/watchlist_item.dart';
import '../../viewmodels/watchlist_viewmodel.dart';

class AddEditMovieScreen extends StatefulWidget {
  final WatchlistItem? item;

  const AddEditMovieScreen({super.key, this.item});

  @override
  State<AddEditMovieScreen> createState() => _AddEditMovieScreenState();
}

class _AddEditMovieScreenState extends State<AddEditMovieScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _genreController = TextEditingController();
  final _yearController = TextEditingController();
  final _ratingController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _posterController = TextEditingController();

  String? _selectedType;
  String? _selectedStatus;

  @override
  void initState() {
    super.initState();

    final item = widget.item;

    if (item != null) {
      _titleController.text = item.title;
      _genreController.text = item.genre;
      _ratingController.text = item.rating?.toString() ?? '';

      _selectedType = item.type;
      _selectedStatus = item.status;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _genreController.dispose();
    _yearController.dispose();
    _ratingController.dispose();
    _descriptionController.dispose();
    _posterController.dispose();
    super.dispose();
  }

  Future<void> _saveMovie() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final viewModel = context.read<WatchlistViewModel>();

    final ratingText = _ratingController.text.trim();
    final existingItem = widget.item;

    final item = WatchlistItem(
      id: existingItem?.id ?? '',
      title: _titleController.text.trim(),
      type: _selectedType!,
      genre: _genreController.text.trim(),
      status: _selectedStatus!,
      rating: ratingText.isEmpty ? null : double.tryParse(ratingText),
    );

    final success = existingItem == null
        ? await viewModel.addWatchlist(item)
        : await viewModel.updateWatchlist(item);

    if (!mounted) return;

    if (success) {
      Navigator.pop(context);

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            existingItem == null
                ? 'Film/drama berhasil ditambahkan!'
                : 'Film/drama berhasil diperbarui!',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(viewModel.errorMessage ?? 'Gagal menyimpan data.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFF111827);
    const accentColor = Color(0xFFA78BFA);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        foregroundColor: Colors.white,
        title: Text(
          widget.item == null ? 'Tambah Film / Drama' : 'Edit Film / Drama',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Informasi Tontonan',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Lengkapi informasi film atau drama yang ingin '
                'kamu masukkan ke watchlist.',
                style: TextStyle(color: Colors.white54),
              ),
              const SizedBox(height: 24),

              _buildLabel('Judul Film / Drama *'),
              _buildTextField(
                controller: _titleController,
                hint: 'Masukkan judul film atau drama',
                icon: Icons.movie_outlined,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Judul wajib diisi';
                  }
                  return null;
                },
              ),

              _buildLabel('Jenis Tontonan *'),
              _buildDropdown<String>(
                value: _selectedType,
                hint: 'Pilih jenis tontonan',
                items: const ['Film', 'Drama'],
                onChanged: (value) {
                  setState(() => _selectedType = value);
                },
                validator: (value) =>
                    value == null ? 'Jenis wajib dipilih' : null,
              ),

              _buildLabel('Genre *'),
              _buildTextField(
                controller: _genreController,
                hint: 'Contoh: Romance, Action, Comedy',
                icon: Icons.category_outlined,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Genre wajib diisi';
                  }
                  return null;
                },
              ),

              _buildLabel('Tahun Rilis *'),
              _buildTextField(
                controller: _yearController,
                hint: 'Contoh: 2024',
                icon: Icons.calendar_today_outlined,
                keyboardType: TextInputType.number,
                validator: (value) {
                  final year = int.tryParse(value ?? '');
                  if (year == null ||
                      year < 1888 ||
                      year > DateTime.now().year) {
                    return 'Masukkan tahun yang valid';
                  }
                  return null;
                },
              ),

              _buildLabel('Status Tontonan *'),
              _buildDropdown<String>(
                value: _selectedStatus,
                hint: 'Pilih status tontonan',
                items: const ['Ingin Ditonton', 'Sedang Ditonton', 'Selesai'],
                onChanged: (value) {
                  setState(() => _selectedStatus = value);
                },
                validator: (value) =>
                    value == null ? 'Status wajib dipilih' : null,
              ),

              _buildLabel('Rating (0 - 5)'),
              _buildTextField(
                controller: _ratingController,
                hint: 'Contoh: 8.5',
                icon: Icons.star_outline,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return null;
                  }

                  final rating = double.tryParse(value);

                  if (rating == null || rating < 0 || rating > 5) {
                    return 'Rating harus antara 0 sampai 5';
                  }

                  return null;
                },
              ),

              _buildLabel('Deskripsi'),
              _buildTextField(
                controller: _descriptionController,
                hint: 'Ceritakan sedikit tentang film atau drama...',
                icon: Icons.description_outlined,
                maxLines: 4,
              ),

              _buildLabel('URL Poster'),
              _buildTextField(
                controller: _posterController,
                hint: 'https://contoh.com/poster.jpg',
                icon: Icons.image_outlined,
                keyboardType: TextInputType.url,
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _saveMovie,
                  icon: const Icon(Icons.save_outlined),
                  label: Text(
                    widget.item == null
                        ? 'Simpan ke Watchlist'
                        : 'Perbarui Watchlist',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 18),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38),
        prefixIcon: Icon(icon, color: const Color(0xFFA78BFA)),
        filled: true,
        fillColor: const Color(0xFF1F2937),
        contentPadding: const EdgeInsets.all(16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        errorMaxLines: 2,
      ),
    );
  }

  Widget _buildDropdown<T>({
    required T? value,
    required String hint,
    required List<T> items,
    required ValueChanged<T?> onChanged,
    String? Function(T?)? validator,
  }) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      hint: Text(hint, style: const TextStyle(color: Colors.white38)),
      dropdownColor: const Color(0xFF1F2937),
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        prefixIcon: const Icon(
          Icons.arrow_drop_down_circle_outlined,
          color: Color(0xFFA78BFA),
        ),
        filled: true,
        fillColor: const Color(0xFF1F2937),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      items: items.map((item) {
        return DropdownMenuItem<T>(value: item, child: Text(item.toString()));
      }).toList(),
      onChanged: onChanged,
      validator: validator,
    );
  }
}
