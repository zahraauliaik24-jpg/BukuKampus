import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/theme_state.dart';
import '../utils/app_colors.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Consumer<ThemeState>(
      builder: (context, themeState, child) {
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Banner berisi foto dan identitas mahasiswa
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 44,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.person,
                      size: 50,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    user?.displayName ?? 'Mahasiswa BukuKampus',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Pengguna BukuKampus',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Informasi akun
            const Text(
              'Informasi Akun',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            Card(
              child: Column(
                children: [
                  _profileInfo(
                    icon: Icons.person_outline,
                    title: 'Nama',
                    subtitle: user?.displayName ?? 'Belum diatur',
                  ),
                  const Divider(height: 1),
                  _profileInfo(
                    icon: Icons.email_outlined,
                    title: 'Email',
                    subtitle: user?.email ?? 'Belum terhubung',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // Pengaturan
            const Text(
              'Pengaturan',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            Card(
              child: SwitchListTile(
                secondary: const Icon(
                  Icons.dark_mode_outlined,
                  color: AppColors.primary,
                ),
                title: const Text('Mode Gelap'),
                subtitle: const Text(
                  'Ubah tampilan aplikasi menjadi gelap',
                  style: TextStyle(fontSize: 12),
                ),
                value: themeState.isDarkMode,
                onChanged: (value) {
                  themeState.toggleTheme(value);
                },
              ),
            ),

            const SizedBox(height: 25),

            // Informasi aplikasi
            const Text(
              'Tentang Aplikasi',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            Card(
              child: const ListTile(
                leading: Icon(
                  Icons.menu_book_outlined,
                  color: AppColors.primary,
                ),
                title: Text('BukuKampus'),
                subtitle: Text('Aplikasi katalog buku mahasiswa'),
                trailing: Text(
                  'Versi 1.0.0',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),

            const Center(
              child: Text(
                'BukuKampus • Teman Membaca Mahasiswa',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ),

            const SizedBox(height: 25),

            // Tombol keluar (paling bawah), AuthGate yang pindah halaman
            OutlinedButton.icon(
              icon: const Icon(Icons.logout),
              label: const Text('Keluar'),
              onPressed: () => FirebaseAuth.instance.signOut(),
            ),
          ],
        );
      },
    );
  }

  Widget _profileInfo({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title, style: const TextStyle(fontSize: 13)),
      subtitle: Text(subtitle),
    );
  }
}