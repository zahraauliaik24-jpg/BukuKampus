
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../services/book_service.dart';
import '../state/reading_list_state.dart';
import '../utils/app_colors.dart';
import 'book_detail_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController =
      TextEditingController();

  final BookService _bookService = BookService();

  Timer? _debounce;

  List<Book> _books = [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _hasSearched = false;

  void _onSearchChanged(String query) {
    _debounce?.cancel();

    if (query.trim().isEmpty) {
      _searchBooks('');
      return;
    }

    _debounce = Timer(
      const Duration(milliseconds: 500),
      () {
        _searchBooks(query);
      },
    );
  }

  Future<void> _searchBooks(String query) async {
    if (query.trim().isEmpty) {
      if (!mounted) return;

      setState(() {
        _books = [];
        _errorMessage = null;
        _isLoading = false;
        _hasSearched = false;
      });

      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _hasSearched = true;
    });

    try {
      final results = await _bookService.searchBooks(query);

      if (!mounted) return;

      setState(() {
        _books = results;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _books = [];
        _isLoading = false;
        _errorMessage = error.toString().replaceFirst(
              'Exception: ',
              '',
            );
      });
    }
  }

  Future<void> _saveBook(Book book) async {
    try {
      final readingState = context.read<ReadingListState>();

      if (readingState.isBookSaved(book.id)) {
        _showMessage('Buku sudah ada di daftar bacaan.');
        return;
      }

      await readingState.addBook(book);

      if (!mounted) return;

      _showMessage('"${book.title}" berhasil disimpan.');
    } catch (error) {
      if (!mounted) return;

      _showMessage('Gagal menyimpan buku: $error');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openBookDetail(Book book) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookDetailPage(book: book),
      ),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Temukan Buku Favoritmu',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Cari buku berdasarkan judul atau nama penulis.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: 20),

              TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onChanged: _onSearchChanged,
                onSubmitted: (value) {
                  _debounce?.cancel();
                  _searchBooks(value);
                },
                decoration: InputDecoration(
                  hintText: 'Masukkan judul atau penulis...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    onPressed: () {
                      _searchController.clear();
                      _debounce?.cancel();
                      _searchBooks('');
                    },
                    icon: const Icon(Icons.close),
                  ),
                  filled: true,
                  fillColor: Theme.of(context).cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: AppColors.border,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: AppColors.border,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: _buildSearchContent(),
        ),
      ],
    );
  }

  Widget _buildSearchContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.wifi_off,
                size: 55,
                color: Colors.grey,
              ),

              const SizedBox(height: 12),

              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 12),

              ElevatedButton(
                onPressed: () {
                  _searchBooks(_searchController.text);
                },
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (_hasSearched && _books.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.menu_book_outlined,
              size: 60,
              color: Colors.grey,
            ),
            SizedBox(height: 12),
            Text('Buku tidak ditemukan.'),
          ],
        ),
      );
    }

    if (!_hasSearched) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search,
              size: 65,
              color: Colors.grey,
            ),
            SizedBox(height: 12),
            Text(
              'Cari buku yang kamu butuhkan.',
              style: TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _books.length,
      itemBuilder: (context, index) {
        return _buildBookCard(_books[index]);
      },
    );
  }

  Widget _buildBookCard(Book book) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Theme.of(context).cardColor,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(
          color: AppColors.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openBookDetail(book),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: book.coverUrl != null &&
                        book.coverUrl!.isNotEmpty
                    ? Image.network(
                        book.coverUrl!,
                        width: 75,
                        height: 105,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _bookPlaceholder();
                        },
                      )
                    : _bookPlaceholder(),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      book.author,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      book.year?.toString() ??
                          'Tahun tidak diketahui',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Consumer<ReadingListState>(
                      builder: (context, readingState, child) {
                        final isSaved =
                            readingState.isBookSaved(book.id);

                        return Align(
                          alignment: Alignment.centerLeft,
                          child: OutlinedButton.icon(
                            onPressed: isSaved
                                ? null
                                : () => _saveBook(book),
                            icon: Icon(
                              isSaved
                                  ? Icons.check
                                  : Icons.bookmark_add_outlined,
                              size: 18,
                            ),
                            label: Text(
                              isSaved
                                  ? 'Tersimpan'
                                  : 'Simpan Buku',
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bookPlaceholder() {
    return Container(
      width: 75,
      height: 105,
      color: AppColors.background,
      child: const Icon(
        Icons.menu_book,
        size: 35,
        color: AppColors.primary,
      ),
    );
  }
}
