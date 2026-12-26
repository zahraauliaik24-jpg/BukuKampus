
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../services/book_service.dart';
import '../state/reading_list_state.dart';
import '../storage/database_helper.dart';
import '../storage/settings_storage.dart';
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
  final SettingsStorage _settingsStorage = SettingsStorage();
  final DatabaseHelper _database = DatabaseHelper.instance;

  Timer? _debounce;

  String _latestQuery = '';
  String _lastSearch = '';
  String? _errorMessage;

  List<Book> _books = [];

  bool _isLoading = false;
  bool _hasSearched = false;
  bool _isOfflineResult = false;

  @override
  void initState() {
    super.initState();
    _loadLastSearch();
  }

  Future<void> _loadLastSearch() async {
    final query = await _settingsStorage.getLastSearch();

    if (mounted) {
      setState(() => _lastSearch = query);
    }
  }

  Future<void> _rememberSearch(String query) async {
    if (query.trim().isEmpty) return;

    if (mounted) {
      setState(() => _lastSearch = query.trim());
    }

    await _settingsStorage.saveLastSearch(query.trim());
  }

  void _quickSearch(String text) {
    _debounce?.cancel();
    _searchController.text = text;
    _searchBooks(text);
    _rememberSearch(text);
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();

    if (query.trim().isEmpty) {
      _searchBooks('');
      return;
    }

    _debounce = Timer(
      const Duration(milliseconds: 500),
      () => _searchBooks(query),
    );
  }

  // Mengubah data buku menjadi format SQLite.
  Map<String, dynamic> _bookToCacheMap(Book book) {
    return {
      'id': book.id,
      'title': book.title,
      'author': book.author,
      'year': book.year,
      'cover_url': book.coverUrl,
      'description': book.description,
    };
  }

  // Menyimpan hasil pencarian API ke SQLite.
  Future<void> _saveBooksToCache(List<Book> books) async {
    for (final book in books) {
      await _database.insertBookCache(_bookToCacheMap(book));
    }
  }

  // Mengambil buku dari SQLite berdasarkan kata pencarian.
  Future<List<Book>> _getBooksFromCache(String query) async {
    final cachedBooks = await _database.getCachedBooks();

    final keyword = query.toLowerCase().trim();

    return cachedBooks
        .where((row) {
          final title =
              (row['title'] ?? '').toString().toLowerCase();

          final author =
              (row['author'] ?? '').toString().toLowerCase();

          return title.contains(keyword) ||
              author.contains(keyword);
        })
        .map((row) {
          return Book(
            id: row['id'] as String,
            title: row['title'] as String,
            author: row['author'] as String,
            year: row['year'] as int?,
            coverUrl: row['cover_url'] as String?,
            description: row['description'] as String?,
          );
        })
        .toList();
  }

  Future<void> _searchBooks(String query) async {
    _latestQuery = query;

    if (query.trim().isEmpty) {
      if (!mounted) return;

      setState(() {
        _books = [];
        _errorMessage = null;
        _isLoading = false;
        _hasSearched = false;
        _isOfflineResult = false;
      });

      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _hasSearched = true;
      _isOfflineResult = false;
    });

    try {
      // Mencoba mengambil data terbaru dari API.
      final results = await _bookService.searchBooks(query);

      if (!mounted || query != _latestQuery) return;

      // Menyimpan hasil API ke SQLite.
      await _saveBooksToCache(results);

      if (!mounted || query != _latestQuery) return;

      setState(() {
        _books = results;
        _isLoading = false;
        _isOfflineResult = false;
      });
    } catch (error) {
      if (!mounted || query != _latestQuery) return;

      // Jika API gagal, mencoba mengambil data lokal.
      try {
        final cachedBooks = await _getBooksFromCache(query);

        if (!mounted || query != _latestQuery) return;

        setState(() {
          _books = cachedBooks;
          _isLoading = false;
          _isOfflineResult = cachedBooks.isNotEmpty;

          _errorMessage = cachedBooks.isEmpty
              ? 'Tidak dapat terhubung ke internet dan '
                  'belum ada buku tersimpan untuk pencarian ini.'
              : null;
        });
      } catch (_) {
        if (!mounted || query != _latestQuery) return;

        setState(() {
          _books = [];
          _isLoading = false;
          _isOfflineResult = false;
          _errorMessage =
              'Gagal mengambil data dari internet maupun penyimpanan lokal.';
        });
      }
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
    _rememberSearch(_searchController.text);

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
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: _buildHeader(),
        ),
        Expanded(
          child: _buildSearchContent(),
        ),
      ],
    );
  }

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
            'Temukan Buku Favoritmu 🔍',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Cari buku berdasarkan judul atau nama penulis.',
            style: TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onChanged: _onSearchChanged,
            onSubmitted: (value) {
              _debounce?.cancel();
              _searchBooks(value);
              _rememberSearch(value);
            },
            decoration: InputDecoration(
              hintText: 'Masukkan judul atau penulis...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                tooltip: 'Hapus',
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
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategory(
    String title,
    String query,
    IconData icon,
    Color background,
    Color foreground,
  ) {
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
      onPressed: () => _quickSearch(query),
    );
  }

  Widget _buildStartContent() {
    const titleStyle = TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.bold,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      children: [
        if (_lastSearch.isNotEmpty) ...[
          const Text('Pencarian Terakhir', style: titleStyle),
          Card(
            child: ListTile(
              leading: const Icon(Icons.history),
              title: Text(_lastSearch),
              trailing: IconButton(
                tooltip: 'Hapus riwayat',
                icon: const Icon(Icons.close),
                onPressed: () async {
                  setState(() => _lastSearch = '');
                  await _settingsStorage.clearLastSearch();
                },
              ),
              onTap: () => _quickSearch(_lastSearch),
            ),
          ),
          const SizedBox(height: 20),
        ],
        const Text('Coba Cari', style: titleStyle),
        const SizedBox(height: 12),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          children: [
            _buildCategory(
              'Teknologi',
              'computer science technology',
              Icons.computer,
              const Color(0xFFE3F2FD),
              const Color(0xFF1565C0),
            ),
            _buildCategory(
              'Pendidikan',
              'education learning',
              Icons.school,
              const Color(0xFFE8F5E9),
              const Color(0xFF2E7D32),
            ),
            _buildCategory(
              'Novel',
              'fiction novel',
              Icons.auto_stories,
              const Color(0xFFF3E5F5),
              const Color(0xFF7B1FA2),
            ),
            _buildCategory(
              'Sains',
              'science',
              Icons.science,
              const Color(0xFFFFF3E0),
              const Color(0xFFE65100),
            ),
          ],
        ),
        const SizedBox(height: 40),
        const Icon(
          Icons.menu_book,
          size: 65,
          color: AppColors.secondary,
        ),
        const SizedBox(height: 12),
        const Text(
          'Cari buku yang kamu butuhkan.',
          textAlign: TextAlign.center,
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
      return _buildStartContent();
    }

    return Column(
      children: [
        if (_isOfflineResult)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            color: Colors.orange.shade100,
            child: const Text(
              'Mode offline: menampilkan buku yang tersimpan di perangkat.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.brown,
                fontSize: 12,
              ),
            ),
          ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _books.length,
            itemBuilder: (context, index) {
              return _buildBookCard(_books[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBookCard(Book book) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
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
