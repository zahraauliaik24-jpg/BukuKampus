import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/theme_state.dart';
import '../utils/app_colors.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  // EDIT PROFIL
  Future<void> _showEditProfile(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final nameController =
        TextEditingController(text: user.displayName ?? '');
    final emailController =
        TextEditingController(text: user.email ?? '');
    final passwordController = TextEditingController();

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        bool obscurePassword = true;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Edit Profil'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Nama Lengkap',
                          prefixIcon: Icon(Icons.person_outline),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nama tidak boleh kosong';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email_outlined),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null ||
                              !RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                                  .hasMatch(value.trim())) {
                            return 'Masukkan email yang valid';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: passwordController,
                        obscureText: obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'Kata Sandi Saat Ini',
                          prefixIcon: const Icon(Icons.lock_outline),
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            icon: Icon(
                              obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            onPressed: () {
                              setDialogState(() {
                                obscurePassword = !obscurePassword;
                              });
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Masukkan kata sandi saat ini';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Kata sandi digunakan untuk memverifikasi perubahan akun.',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () =>
                      Navigator.pop(dialogContext, false),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      Navigator.pop(dialogContext, true);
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

    if (result != true) {
      nameController.dispose();
      emailController.dispose();
      passwordController.dispose();
      return;
    }

    try {
      final currentEmail = user.email;

      if (currentEmail == null) {
        throw Exception('Email akun tidak tersedia.');
      }

      final credential = EmailAuthProvider.credential(
        email: currentEmail,
        password: passwordController.text,
      );

      await user.reauthenticateWithCredential(credential);

      final newName = nameController.text.trim();
      final newEmail = emailController.text.trim();

      if (newName != user.displayName) {
        await user.updateDisplayName(newName);
      }

      final emailChanged = newEmail != currentEmail;

      if (emailChanged) {
        await user.verifyBeforeUpdateEmail(newEmail);
      }

      await user.reload();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              emailChanged
                  ? 'Periksa email baru untuk verifikasi perubahan email.'
                  : 'Profil berhasil diperbarui.',
            ),
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_authError(e.code))),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal memperbarui profil.'),
          ),
        );
      }
    } finally {
      nameController.dispose();
      emailController.dispose();
      passwordController.dispose();
    }
  }

  // UBAH KATA SANDI
  Future<void> _showChangePassword(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null) return;

    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmController = TextEditingController();

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Ubah Kata Sandi'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: oldPasswordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Kata Sandi Lama',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Masukkan kata sandi lama';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: newPasswordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Kata Sandi Baru',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.length < 6) {
                        return 'Minimal 6 karakter';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: confirmController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Konfirmasi Kata Sandi Baru',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value != newPasswordController.text) {
                        return 'Kata sandi tidak sama';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    if (result == true) {
      try {
        final credential = EmailAuthProvider.credential(
          email: user.email!,
          password: oldPasswordController.text,
        );

        await user.reauthenticateWithCredential(credential);
        await user.updatePassword(newPasswordController.text);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Kata sandi berhasil diubah.'),
            ),
          );
        }
      } on FirebaseAuthException catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(_authError(e.code))),
          );
        }
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Gagal mengubah kata sandi.'),
            ),
          );
        }
      }
    }

    oldPasswordController.dispose();
    newPasswordController.dispose();
    confirmController.dispose();
  }

  // PESAN ERROR FIREBASE
  String _authError(String code) {
    switch (code) {
      case 'wrong-password':
      case 'invalid-credential':
        return 'Kata sandi saat ini salah.';
      case 'email-already-in-use':
        return 'Email sudah digunakan akun lain.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah.';
      case 'requires-recent-login':
        return 'Silakan login kembali sebelum melakukan perubahan.';
      case 'network-request-failed':
        return 'Periksa koneksi internet kamu.';
      default:
        return 'Terjadi kesalahan. Silakan coba kembali.';
    }
  }

  // KELUAR AKUN
  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Keluar dari Akun'),
          content: const Text(
            'Apakah kamu yakin ingin keluar dari BukuKampus?',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await FirebaseAuth.instance.signOut();
    }
  }

  // INFORMASI
  void _showInfo(
    BuildContext context,
    String title,
    String message,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeState>(
      builder: (context, themeState, child) {
        final user = FirebaseAuth.instance.currentUser;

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
                  Text(
                    user?.email ?? 'Pengguna BukuKampus',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            _sectionTitle('Akun'),
            _menuCard(
              context,
              children: [
                _menuTile(
                  icon: Icons.person_outline,
                  title: 'Edit Profil',
                  subtitle: 'Ubah nama dan email akun',
                  onTap: () => _showEditProfile(context),
                ),
                _menuDivider(),
                _menuTile(
                  icon: Icons.lock_outline,
                  title: 'Ubah Kata Sandi',
                  subtitle: 'Perbarui kata sandi akun',
                  onTap: () => _showChangePassword(context),
                ),
              ],
            ),

            const SizedBox(height: 24),

            _sectionTitle('Pengaturan'),
            _menuCard(
              context,
              children: [
                SwitchListTile(
                  secondary: const Icon(
                    Icons.dark_mode_outlined,
                    color: AppColors.primary,
                  ),
                  title: const Text('Mode Gelap'),
                  subtitle: const Text(
                    'Ubah tampilan aplikasi',
                    style: TextStyle(fontSize: 12),
                  ),
                  value: themeState.isDarkMode,
                  onChanged: themeState.toggleTheme,
                ),
                _menuDivider(),
                _menuTile(
                  icon: Icons.notifications_outlined,
                  title: 'Notifikasi',
                  subtitle: 'Informasi notifikasi aplikasi',
                  onTap: () => _showInfo(
                    context,
                    'Notifikasi',
                    'Pengaturan izin notifikasi BukuKampus '
                        'dapat dilakukan melalui pengaturan perangkat.',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            _sectionTitle('Lainnya'),
            _menuCard(
              context,
              children: [
                _menuTile(
                  icon: Icons.help_outline,
                  title: 'Bantuan',
                  onTap: () => _showInfo(
                    context,
                    'Bantuan BukuKampus',
                    'BukuKampus membantu mahasiswa mencari buku '
                        'dan mengelola daftar bacaan. Gunakan menu '
                        'Jelajahi untuk mencari buku dan simpan buku '
                        'yang ingin kamu baca.',
                  ),
                ),
                _menuDivider(),
                _menuTile(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Kebijakan Privasi',
                  onTap: () => _showInfo(
                    context,
                    'Kebijakan Privasi',
                    'Informasi akun digunakan untuk proses login '
                        'dan pengelolaan akun. Data daftar bacaan '
                        'digunakan untuk mendukung fitur aplikasi.',
                  ),
                ),
                _menuDivider(),
                _menuTile(
                  icon: Icons.info_outline,
                  title: 'Tentang Aplikasi',
                  subtitle: 'BukuKampus • Versi 1.0.0',
                  onTap: () => _showInfo(
                    context,
                    'Tentang BukuKampus',
                    'BukuKampus adalah aplikasi katalog buku '
                        'yang membantu mahasiswa mencari buku '
                        'dan mengelola daftar bacaan.',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // TOMBOL KELUAR
            OutlinedButton.icon(
              onPressed: () => _logout(context),
              icon: const Icon(Icons.logout),
              label: const Text('Keluar dari Akun'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),

            const SizedBox(height: 20),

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

            const SizedBox(height: 20),
          ],
        );
      },
    );
  }

  // JUDUL BAGIAN
  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // CARD MENU
  Widget _menuCard(
    BuildContext context, {
    required List<Widget> children,
  }) {
    return Card(
      child: Column(children: children),
    );
  }

  // PEMISAH MENU
  Widget _menuDivider() {
    return const Divider(height: 1, indent: 55);
  }

  // ITEM MENU
  Widget _menuTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle,
              style: const TextStyle(fontSize: 12),
            ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}