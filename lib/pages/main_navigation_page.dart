
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/reading_list_state.dart';
import '../state/theme_state.dart';
import 'home_page.dart';

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() =>
      _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    HomePage(),
    SearchPlaceholderPage(),
    ReadingPlaceholderPage(),
    ProfilePlaceholderPage(),
  ];

  final List<String> _titles = [
    'BukuKampus',
    'Cari Buku',
    'Daftar Bacaan',
    'Profil',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _titles[_selectedIndex],
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          if (_selectedIndex == 0)
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.notifications_none),
            ),
        ],
      ),

      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.search),
            label: 'Cari Buku',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Bacaan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

// Halaman sementara pencarian
class SearchPlaceholderPage extends StatelessWidget {
  const SearchPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Halaman Cari Buku',
        style: TextStyle(fontSize: 20),
      ),
    );
  }
}

// Halaman sementara daftar bacaan
class ReadingPlaceholderPage extends StatelessWidget {
  const ReadingPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ReadingListState>(
      builder: (context, readingState, child) {
        if (readingState.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (readingState.items.isEmpty) {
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
                Text(
                  'Belum ada buku di daftar bacaan.',
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: readingState.items.length,
          itemBuilder: (context, index) {
            final item = readingState.items[index];

            return ListTile(
              leading: const Icon(Icons.book_outlined),
              title: Text(item.book.title),
              subtitle: Text(item.book.author),
            );
          },
        );
      },
    );
  }
}

// Halaman sementara profil
class ProfilePlaceholderPage extends StatelessWidget {
  const ProfilePlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeState>(
      builder: (context, themeState, child) {
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const CircleAvatar(
              radius: 40,
              child: Icon(Icons.person, size: 45),
            ),
            const SizedBox(height: 16),
            const Center(
              child: Text(
                'Profil Mahasiswa',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 24),
            SwitchListTile(
              title: const Text('Mode Gelap'),
              secondary: const Icon(Icons.dark_mode_outlined),
              value: themeState.isDarkMode,
              onChanged: (value) {
                themeState.toggleTheme(value);
              },
            ),
          ],
        );
      },
    );
  }
}

