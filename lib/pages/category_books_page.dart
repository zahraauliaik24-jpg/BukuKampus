import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../services/book_service.dart';
import '../state/reading_list_state.dart';
import '../utils/app_colors.dart';

class CategoryBooksPage extends StatefulWidget {
  final String title;
  final String query;

  const CategoryBooksPage({
    super.key,
    required this.title,
    required this.query,
  });

  @override
  State<CategoryBooksPage> createState() =>
      _CategoryBooksPageState();
}

class _CategoryBooksPageState extends State<CategoryBooksPage> {
  final BookService _bookService = BookService();

  final TextEditingController _searchController =
      TextEditingController();

  late Future<List<Book>> _booksFuture;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  void _loadBooks({String keyword = ''}) {
    final searchQuery = keyword.trim().isEmpty
        ? widget.query
        : '${widget.query} ${keyword.trim()}';

    setState(() {
      _booksFuture = _bookService.searchBooks(searchQuery);
    });
  }

  Future<void> _saveBook(Book book) async {
    try {
      await context.read<ReadingListState>().addBook(book);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"${book.title}" berhasil disimpan.'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan buku: $error'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _showBookDetails(Book book) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: book.coverUrl != null
                      ? Image.network(
                          book.coverUrl!,
                          height: 190,
                          fit: BoxFit.contain,
                          errorBuilder:
                              (context, error, stackTrace) {
                            return _placeholder(height: 190);
                          },
                        )
                      : _placeholder(height: 190),
                ),
                const SizedBox(height: 18),
                Text(
                  book.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  book.author,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Tahun terbit: ${book.year ?? "Tidak diketahui"}',
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: Consumer<ReadingListState>(
                    builder: (context, state, child) {
                      final isSaved =
                          state.isBookSaved(book.id);

                      return ElevatedButton.icon(
                        onPressed: isSaved
                            ? null
                            : () async {
                                await _saveBook(book);

                                if (sheetContext.mounted) {
                                  Navigator.pop(sheetContext);
                                }
                              },
                        icon: Icon(
                          isSaved
                              ? Icons.check
                              : Icons.bookmark_add_outlined,
                        ),
                        label: Text(
                          isSaved
                              ? 'Sudah Tersimpan'
                              : 'Simpan ke Daftar Bacaan',
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _placeholder({double height = 145}) {
    return Container(
      height: height,
      width: double.infinity,
      color: AppColors.background,
      child: const Icon(
        Icons.menu_book,
        size: 45,
        color: AppColors.primary,
      ),
    );
  }

  // Kartu buku dengan ukuran cover yang lebih kecil.
  Widget _buildBookCard(Book book) {
    return InkWell(
      onTap: () => _showBookDetails(book),
      borderRadius: BorderRadius.circular(14),
      child: Card(
        elevation: 0,
        color: Theme.of(context).cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(
            color: AppColors.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 145,
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: book.coverUrl != null
                    ? Image.network(
                        book.coverUrl!,
                        fit: BoxFit.contain,
                        errorBuilder:
                            (context, error, stackTrace) {
                          return _placeholder(height: 145);
                        },
                      )
                    : _placeholder(height: 145),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(10, 5, 10, 3),
              child: Text(
                book.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
              ),
              child: Text(
                book.author,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                ),
              ),
            ),

            const Spacer(),

            Padding(
              padding: const EdgeInsets.fromLTRB(6, 0, 6, 4),
              child: Consumer<ReadingListState>(
                builder: (context, state, child) {
                  final isSaved =
                      state.isBookSaved(book.id);

                  return SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed: isSaved
                          ? null
                          : () => _saveBook(book),
                      icon: Icon(
                        isSaved
                            ? Icons.check
                            : Icons.bookmark_add_outlined,
                        size: 15,
                      ),
                      label: Text(
                        isSaved ? 'Tersimpan' : 'Simpan',
                        style: const TextStyle(
                          fontSize: 11,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (value) {
                _loadBooks(keyword: value);
              },
              decoration: InputDecoration(
                hintText: 'Cari dalam ${widget.title}...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  onPressed: () {
                    _searchController.clear();
                    _loadBooks();
                  },
                  icon: const Icon(Icons.close),
                ),
                filled: true,
                fillColor: Theme.of(context).cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),

          Expanded(
            child: FutureBuilder<List<Book>>(
              future: _booksFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.wifi_off,
                          size: 50,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Gagal memuat daftar buku.',
                        ),
                        TextButton(
                          onPressed: () => _loadBooks(),
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  );
                }

                final books = (snapshot.data ?? [])
                    .where((book) =>
                        book.coverUrl != null &&
                        book.coverUrl!.contains('/b/id/'))
                    .toList();

                if (books.isEmpty) {
                  return const Center(
                    child: Text(
                      'Belum ada buku ditemukan.',
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(14),
                  gridDelegate:
                      const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 190,
                    mainAxisExtent: 255,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 14,
                  ),
                  itemCount: books.length,
                  itemBuilder: (context, index) {
                    return _buildBookCard(books[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}