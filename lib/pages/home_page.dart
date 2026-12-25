import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/book.dart';
import '../services/book_service.dart';
import '../state/reading_list_state.dart';
import '../utils/app_colors.dart';
import 'book_detail_page.dart';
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
    _popularBooks = _bookService.searchBooks('subject:programming');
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

  // Buku berstatus "sedang dibaca", maksimal 3
  Widget _buildContinueReading() {
    return Consumer<ReadingListState>(
      builder: (context, state, _) {
        final items = state.currentlyReading.take(3).toList();

        if (items.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Lanjutkan Membaca',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: widget.onOpenReadingList,
                  child: const Text('Lihat Semua'),
                ),
              ],
            ),
            for (final item in items)
              Card(
                child: ListTile(
                  leading: item.book.coverUrl != null
                      ? Image.network(
                          item.book.coverUrl!,
                          width: 40,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.menu_book),
                        )
                      : const Icon(Icons.menu_book),
                  title: Text(
                    item.book.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    item.book.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BookDetailPage(book: item.book),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 28),
          ],
        );
      },
    );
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

  Widget _largeBookPlaceholder({double height = 190}) {
    return Container(
      width: 135,
      height: height,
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

             final books = (snapshot.data ?? [])
                .where((book) =>
                    book.coverUrl != null && book.coverUrl!.contains('/b/id/'))
                .toList();

              if (books.isEmpty) {
                return const Center(child: Text('Belum ada buku'));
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
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BookDetailPage(book: book),
                        ),
                      ),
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
                                            _largeBookPlaceholder(height: 165),
                                  )
                                : _largeBookPlaceholder(height: 165),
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
    // Warna latar dan ikon tiap kategori
    final (background, foreground) = switch (title) {
      'Teknologi' => (const Color(0xFFE3F2FD), const Color(0xFF1565C0)),
      'Pendidikan' => (const Color(0xFFE8F5E9), const Color(0xFF2E7D32)),
      'Novel' => (const Color(0xFFF3E5F5), const Color(0xFF7B1FA2)),
      _ => (const Color(0xFFFFF3E0), const Color(0xFFE65100)),
    };

    return ActionChip(
      avatar: Icon(icon, size: 18, color: foreground),
      label: Text(title),
      labelStyle: TextStyle(
        color: foreground,
        fontWeight: FontWeight.w600,
      ),
      backgroundColor: background,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      onPressed: () => _openCategory(title: title, query: query),
    );
  }

  // Banner biru berisi sapaan dan pencarian
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Selamat Datang! 👋',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Temukan bacaan menarik untuk menemani kegiatan kuliahmu.',
            style: TextStyle(fontSize: 14, color: Colors.white),
          ),
          const SizedBox(height: 18),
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
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Jumlah buku per status
  Widget _buildReadingSummary() {
    return Consumer<ReadingListState>(
      builder: (context, state, _) {
        Widget item(String label, int total, IconData icon, Color color) {
          return Expanded(
            child: Card(
              child: InkWell(
                onTap: widget.onOpenReadingList,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    children: [
                      Icon(icon, color: color),
                      const SizedBox(height: 4),
                      Text(
                        '$total',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return Row(
          children: [
            item('Ingin dibaca', state.wantToRead.length,
                Icons.bookmark_outline, Colors.orange),
            item('Sedang dibaca', state.currentlyReading.length,
                Icons.auto_stories, AppColors.secondary),
            item('Selesai', state.finished.length,
                Icons.check_circle_outline, AppColors.success),
          ],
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
              _buildHeader(),
              const SizedBox(height: 16),
              _buildReadingSummary(),
              const SizedBox(height: 24),

              // Lanjutkan Membaca
              _buildContinueReading(),

              // Rekomendasi
              _buildBookSection(
                title: 'Rekomendasi untukmu',
                subtitle: 'Pilihan bacaan untuk menemani aktivitasmu.',
                query: 'subject:programming',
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

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}