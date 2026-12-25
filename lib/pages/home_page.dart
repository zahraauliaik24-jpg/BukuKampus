
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../services/book_service.dart';
import '../state/reading_list_state.dart';
import '../utils/app_colors.dart';
import 'category_books_page.dart';

class HomePage extends StatefulWidget {
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenReadingList;

  const HomePage({
    super.key,
    required this.onOpenSearch,
    required this.onOpenReadingList,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final BookService _bookService = BookService();

  late Future<List<Book>> _popularBooks;
  late Future<List<Book>> _novelBooks;
  late Future<List<Book>> _technologyBooks;
  late Future<List<Book>> _educationBooks;
  late Future<List<Book>> _scienceBooks;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  void _loadBooks() {
    _popularBooks = _bookService.searchBooks('popular books');
    _novelBooks = _bookService.searchBooks('fiction novel');
    _technologyBooks =
        _bookService.searchBooks('computer science technology');
    _educationBooks =
        _bookService.searchBooks('education learning');
    _scienceBooks = _bookService.searchBooks('science');
  }

  Future<void> _refreshBooks() async {
    setState(() {
      _loadBooks();
    });

    await Future.wait([
      _popularBooks,
      _novelBooks,
      _technologyBooks,
      _educationBooks,
      _scienceBooks,
    ]);
  }

  // Membuka katalog berdasarkan kategori
  void _openCategory({
    required String title,
    required String query,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryBooksPage(
          title: title,
          query: query,
        ),
      ),
    );
  }

  // Detail buku
  void _showBookDetails(Book book) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 45,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: book.coverUrl != null
                          ? Image.network(
                              book.coverUrl!,
                              height: 190,
                              width: 135,
                              fit: BoxFit.cover,
                              errorBuilder:
                                  (context, error, stackTrace) =>
                                      _largeBookPlaceholder(),
                            )
                          : _largeBookPlaceholder(),
                    ),
                  ),
                  const SizedBox(height: 20),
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
                  const SizedBox(height: 8),
                  Text(
                    'Tahun terbit: ${book.year?.toString() ?? "Tidak diketahui"}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: Consumer<ReadingListState>(
                      builder: (context, readingState, child) {
                        final isSaved =
                            readingState.isBookSaved(book.id);

                        return ElevatedButton.icon(
                          onPressed: isSaved
                              ? null
                              : () async {
                                  try {
                                    await context
                                        .read<ReadingListState>()
                                        .addBook(book);

                                    if (!sheetContext.mounted) return;

                                    Navigator.pop(sheetContext);

                                    if (!mounted) return;

                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Buku berhasil ditambahkan ke daftar bacaan.',
                                        ),
                                      ),
                                    );
                                  } catch (error) {
                                    if (!sheetContext.mounted) return;

                                    ScaffoldMessenger.of(sheetContext)
                                        .showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Gagal menyimpan buku: $error',
                                        ),
                                      ),
                                    );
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
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.all(14),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _largeBookPlaceholder() {
    return Container(
      width: 135,
      height: 190,
      color: AppColors.background,
      child: const Icon(
        Icons.menu_book,
        size: 55,
        color: AppColors.primary,
      ),
    );
  }

  // Bagian daftar buku
  Widget _buildBookSection({
    required String title,
    required String subtitle,
    required String query,
    required Future<List<Book>> future,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                _openCategory(
                  title: title,
                  query: query,
                );
              },
              child: const Text('Lihat Semua'),
            ),
          ],
        ),
        Text(
          subtitle,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 245,
          child: FutureBuilder<List<Book>>(
            future: future,
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: TextButton.icon(
                    onPressed: _refreshBooks,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Gagal memuat. Coba lagi'),
                  ),
                );
              }

              final books = snapshot.data ?? [];

              if (books.isEmpty) {
                return const Center(
                  child: Text('Belum ada buku ditemukan.'),
                );
              }

              return ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: books.take(10).length,
                separatorBuilder: (context, index) =>
                    const SizedBox(width: 14),
                itemBuilder: (context, index) {
                  final book = books[index];

                  return SizedBox(
                    width: 135,
                    child: InkWell(
                      onTap: () => _showBookDetails(book),
                      borderRadius: BorderRadius.circular(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: book.coverUrl != null
                                ? Image.network(
                                    book.coverUrl!,
                                    height: 165,
                                    width: 135,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            _largeBookPlaceholder(),
                                  )
                                : _largeBookPlaceholder(),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            book.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            book.author,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // Tombol kategori
  Widget _buildCategory({
    required String title,
    required String query,
    required IconData icon,
  }) {
    return ActionChip(
      avatar: Icon(
        icon,
        size: 18,
        color: AppColors.primary,
      ),
      label: Text(title),
      backgroundColor: Theme.of(context).cardColor,
      side: const BorderSide(color: AppColors.border),
      onPressed: () {
        _openCategory(
          title: title,
          query: query,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'BukuKampus',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Notifikasi',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Belum ada notifikasi baru.'),
                ),
              );
            },
            icon: const Icon(Icons.notifications_none),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshBooks,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Selamat Datang! 👋',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Temukan bacaan menarik untuk menemani kegiatan kuliahmu.',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 22),

              // Pencarian bebas
              InkWell(
                onTap: widget.onOpenSearch,
                borderRadius: BorderRadius.circular(14),
                child: IgnorePointer(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Cari judul atau penulis buku...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Theme.of(context).cardColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppColors.border,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // Rekomendasi
              _buildBookSection(
                title: 'Rekomendasi untukmu',
                subtitle: 'Pilihan bacaan untuk menemani aktivitasmu.',
                query: 'popular books',
                future: _popularBooks,
              ),

              const SizedBox(height: 28),

              // Kategori
              const Text(
                'Jelajahi Kategori',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 9,
                runSpacing: 9,
                children: [
                  _buildCategory(
                    title: 'Teknologi',
                    query: 'computer science technology',
                    icon: Icons.computer,
                  ),
                  _buildCategory(
                    title: 'Pendidikan',
                    query: 'education learning',
                    icon: Icons.school,
                  ),
                  _buildCategory(
                    title: 'Novel',
                    query: 'fiction novel',
                    icon: Icons.auto_stories,
                  ),
                  _buildCategory(
                    title: 'Sains',
                    query: 'science',
                    icon: Icons.science,
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Buku populer
              _buildBookSection(
                title: 'Buku Populer',
                subtitle: 'Berbagai buku yang bisa kamu temukan.',
                query: 'popular books',
                future: _popularBooks,
              ),

              const SizedBox(height: 28),

              // Novel
              _buildBookSection(
                title: 'Rekomendasi Novel',
                subtitle: 'Temukan cerita menarik untuk dibaca.',
                query: 'fiction novel',
                future: _novelBooks,
              ),

              const SizedBox(height: 28),

              // Teknologi
              _buildBookSection(
                title: 'Referensi Teknologi',
                subtitle: 'Buku komputer, pemrograman, dan teknologi.',
                query: 'computer science technology',
                future: _technologyBooks,
              ),

              const SizedBox(height: 28),

              // Pendidikan
              _buildBookSection(
                title: 'Buku Pendidikan',
                subtitle: 'Referensi untuk belajar dan perkuliahan.',
                query: 'education learning',
                future: _educationBooks,
              ),

              const SizedBox(height: 28),

              // Sains
              _buildBookSection(
                title: 'Buku Sains',
                subtitle: 'Jelajahi pengetahuan dan ilmu sains.',
                query: 'science',
                future: _scienceBooks,
              ),

              const SizedBox(height: 28),

              // Daftar bacaan
              const Text(
                'Aktivitas Membaca',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Material(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  onTap: widget.onOpenReadingList,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.border,
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.bookmark_outline,
                          color: AppColors.primary,
                          size: 32,
                        ),
                        SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Daftar Bacaanmu',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Lihat dan kelola buku yang sudah kamu simpan.',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                      ],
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
}
