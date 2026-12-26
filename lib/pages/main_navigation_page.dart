
import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import 'home_page.dart';
import 'search_page.dart';
import 'reading_list_page.dart';
import 'profile_page.dart';
import 'scan_page.dart';
import 'all_book_notes_page.dart';

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() =>
      _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _selectedIndex = 0;

  final List<String> _titles = [
    'Buku Kampus',
    'Jelajahi Buku',
    'Scan Buku',
    'Daftar Bacaan',
    'Profil Mahasiswa',
  ];

  void _selectPage(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _openSearch() {
    _selectPage(1);
  }

  void _openReadingList() {
    _selectPage(3);
  }

  void _openNotes() {
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AllBookNotesPage(),
      ),
    );
  }

  Widget _buildScanPage() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.document_scanner_outlined,
                size: 50,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Scan Buku',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Pindai barcode ISBN pada buku untuk menemukan informasi buku.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ScanPage(),
                  ),
                );
              },
              icon: const Icon(Icons.camera_alt_outlined),
              label: const Text('Mulai Scan'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavigationItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final bool isSelected = _selectedIndex == index;

    return Expanded(
      child: InkWell(
        onTap: () => _selectPage(index),
        child: SizedBox(
          height: 70,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFFDCE8F8)
                      : Colors.transparent,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textSecondary,
                  size: 24,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected
                      ? FontWeight.bold
                      : FontWeight.normal,
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScanNavigationItem() {
    final bool isSelected = _selectedIndex == 2;

    return Expanded(
      child: InkWell(
        onTap: () => _selectPage(2),
        child: SizedBox(
          height: 70,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Transform.translate(
                offset: const Offset(0, -12),
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : const Color(0xFFE5EDF8),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.10),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.document_scanner_outlined,
                    color: isSelected
                        ? Colors.white
                        : AppColors.primary,
                    size: 27,
                  ),
                ),
              ),
              Transform.translate(
                offset: const Offset(0, -9),
                child: Text(
                  'Scan',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required int index,
  }) {
    final selected = _selectedIndex == index;

    return ListTile(
      leading: Icon(
        icon,
        color: selected ? AppColors.primary : null,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          color: selected ? AppColors.primary : null,
        ),
      ),
      selected: selected,
      onTap: () {
        Navigator.pop(context);
        _selectPage(index);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      HomePage(
        onOpenSearch: _openSearch,
        onOpenReadingList: _openReadingList,
      ),
      const SearchPage(),
      _buildScanPage(),
      const ReadingListPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _titles[_selectedIndex],
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 28,
                  horizontal: 20,
                ),
                color: AppColors.primary,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.asset(
                      'assets/images/logo_buku_kampus.png',
                      width: 85,
                      height: 85,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.menu_book,
                        color: Colors.white,
                        size: 65,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Buku Kampus',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'Temukan dan kelola bacaanmu',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              _buildDrawerItem(
                icon: Icons.home_outlined,
                title: 'Beranda',
                index: 0,
              ),
              _buildDrawerItem(
                icon: Icons.explore_outlined,
                title: 'Jelajahi Buku',
                index: 1,
              ),
              _buildDrawerItem(
                icon: Icons.document_scanner_outlined,
                title: 'Scan Buku',
                index: 2,
              ),
              _buildDrawerItem(
                icon: Icons.bookmark_border,
                title: 'Daftar Bacaan',
                index: 3,
              ),
              ListTile(
                leading: const Icon(Icons.note_alt_outlined),
                title: const Text('Catatan Pribadi'),
                onTap: _openNotes,
              ),
              _buildDrawerItem(
                icon: Icons.person_outline,
                title: 'Profil Mahasiswa',
                index: 4,
              ),
              const Spacer(),
              const Divider(),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Buku Kampus v1.0.0',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 76,
            child: Row(
              children: [
                _buildNavigationItem(
                  icon: Icons.home_outlined,
                  label: 'Home',
                  index: 0,
                ),
                _buildNavigationItem(
                  icon: Icons.explore_outlined,
                  label: 'Jelajahi',
                  index: 1,
                ),
                _buildScanNavigationItem(),
                _buildNavigationItem(
                  icon: Icons.bookmark_border,
                  label: 'Bacaan',
                  index: 3,
                ),
                _buildNavigationItem(
                  icon: Icons.person_outline,
                  label: 'Profil',
                  index: 4,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
