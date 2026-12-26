
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../models/book_note.dart';
import '../services/book_service.dart';
import '../state/book_note_state.dart';
import '../utils/app_colors.dart';

class AllBookNotesPage extends StatefulWidget {
  const AllBookNotesPage({super.key});

  @override
  State<AllBookNotesPage> createState() =>
      _AllBookNotesPageState();
}

class _AllBookNotesPageState extends State<AllBookNotesPage> {
  final BookService _bookService = BookService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Catatan Pribadi',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Consumer<BookNoteState>(
            builder: (context, state, child) {
              return IconButton(
                tooltip: 'Sinkronisasi',
                onPressed: state.isSyncing
                    ? null
                    : () async {
                        await state.fetchNotesFromFirestore();
                        await state.syncPendingNotes();

                        if (!context.mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Proses sinkronisasi selesai.',
                            ),
                          ),
                        );
                      },
                icon: state.isSyncing
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.sync),
              );
            },
          ),
        ],
      ),

      // Tombol tambah catatan.
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: _addNote,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Catatan'),
      ),

      body: Consumer<BookNoteState>(
        builder: (context, state, child) {
          final notes = state.notes;

          if (state.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (notes.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.note_alt_outlined,
                      size: 75,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Belum Ada Catatan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tambahkan catatan pribadi dari buku yang kamu baca.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _addNote,
                      icon: const Icon(Icons.add),
                      label: const Text('Buat Catatan'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: notes.length,
            itemBuilder: (context, index) {
              final note = notes[index];

              return Card(
                color: Theme.of(context).cardColor,
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.menu_book_outlined,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              note.bookTitle,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        note.note,
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 13,
                            color: Colors.grey.shade600,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            _formatDate(note.createdAt),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: 'Edit',
                            onPressed: () => _editNote(note),
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: Colors.blue,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Hapus',
                            onPressed: () => _deleteNote(note),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Icon(
                            note.syncStatus == 'synced'
                                ? Icons.cloud_done_outlined
                                : Icons.cloud_upload_outlined,
                            size: 16,
                            color: note.syncStatus == 'synced'
                                ? Colors.green
                                : Colors.orange,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            note.syncStatus == 'synced'
                                ? 'Tersinkronisasi'
                                : 'Menunggu sinkronisasi',
                            style: TextStyle(
                              fontSize: 11,
                              color: note.syncStatus == 'synced'
                                  ? Colors.green
                                  : Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // Menambahkan catatan langsung dari halaman Catatan Pribadi.
  Future<void> _addNote() async {
    final searchController = TextEditingController();
    final noteController = TextEditingController();

    List<Book> searchResults = [];
    Book? selectedBook;

    bool isSearching = false;
    String? searchError;

    final noteState = context.read<BookNoteState>();

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> searchBooks() async {
              final query = searchController.text.trim();

              if (query.isEmpty) return;

              setDialogState(() {
                isSearching = true;
                searchError = null;
                searchResults = [];
                selectedBook = null;
              });

              try {
                final results =
                    await _bookService.searchBooks(query);

                setDialogState(() {
                  searchResults = results;
                  isSearching = false;

                  if (results.isEmpty) {
                    searchError = 'Buku tidak ditemukan.';
                  }
                });
              } catch (e) {
                setDialogState(() {
                  isSearching = false;
                  searchError = e.toString();
                });
              }
            }

            return AlertDialog(
              title: const Text('Tambah Catatan'),
              content: SizedBox(
                width: 450,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Cari Buku',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),

                      TextField(
                        controller: searchController,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => searchBooks(),
                        decoration: InputDecoration(
                          hintText: 'Masukkan judul buku...',
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            onPressed:
                                isSearching ? null : searchBooks,
                            icon: const Icon(Icons.search),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      if (isSearching)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: CircularProgressIndicator(),
                          ),
                        ),

                      if (searchError != null)
                        Text(
                          searchError!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 13,
                          ),
                        ),

                      if (searchResults.isNotEmpty)
                        const Text(
                          'Pilih buku:',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                      if (searchResults.isNotEmpty)
                        SizedBox(
                          height: 180,
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: searchResults.length,
                            itemBuilder: (context, index) {
                              final book = searchResults[index];

                              return ListTile(
                                dense: true,
                                selected: selectedBook?.id == book.id,
                                leading: const Icon(
                                  Icons.menu_book,
                                  color: AppColors.primary,
                                ),
                                title: Text(
                                  book.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: Text(
                                  book.author,
                                  maxLines: 1,
                                ),
                                onTap: () {
                                  setDialogState(() {
                                    selectedBook = book;
                                  });
                                },
                              );
                            },
                          ),
                        ),

                      const SizedBox(height: 16),

                      const Text(
                        'Buku Terpilih',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        selectedBook?.title ??
                            'Belum ada buku yang dipilih.',
                        style: TextStyle(
                          color: selectedBook == null
                              ? Colors.grey
                              : AppColors.primary,
                        ),
                      ),

                      const SizedBox(height: 16),

                      const Text(
                        'Isi Catatan',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 8),

                      TextField(
                        controller: noteController,
                        maxLines: 5,
                        minLines: 3,
                        decoration: const InputDecoration(
                          hintText: 'Tuliskan catatan buku...',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: selectedBook == null ||
                          noteController.text.trim().isEmpty
                      ? null
                      : () async {
                          final book = selectedBook!;
                          final text = noteController.text.trim();

                          try {
                            await noteState.addNote(
                              bookId: book.id,
                              bookTitle: book.title,
                              note: text,
                            );

                            if (!dialogContext.mounted) return;

                            Navigator.pop(dialogContext);

                            if (!mounted) return;

                            ScaffoldMessenger.of(this.context)
                                .showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Catatan berhasil disimpan.',
                                ),
                              ),
                            );
                          } catch (e) {
                            if (!dialogContext.mounted) return;

                            ScaffoldMessenger.of(dialogContext)
                                .showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Gagal menyimpan catatan: $e',
                                ),
                              ),
                            );
                          }
                        },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    searchController.dispose();
    noteController.dispose();
  }

  // Mengedit catatan.
  Future<void> _editNote(BookNote note) async {
    final controller = TextEditingController(text: note.note);
    final noteState = context.read<BookNoteState>();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Catatan'),
          content: TextField(
            controller: controller,
            maxLines: 5,
            decoration: const InputDecoration(
              hintText: 'Tulis catatan...',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final text = controller.text.trim();

                if (text.isEmpty || note.id == null) return;

                await noteState.updateNote(
                  note.id!,
                  text,
                );

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    controller.dispose();
  }

  // Menghapus catatan.
  Future<void> _deleteNote(BookNote note) async {
    final noteState = context.read<BookNoteState>();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Catatan?'),
          content: const Text(
            'Apakah kamu yakin ingin menghapus catatan ini?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Hapus',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirm == true && note.id != null) {
      await noteState.deleteNote(note.id!);
    }
  }

  // Format tanggal.
  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }
}
