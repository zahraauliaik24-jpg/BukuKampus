
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Mengambil pengguna yang sedang login.
  User? get currentUser => _auth.currentUser;

  // Mengambil UID pengguna.
  String? get currentUserId => _auth.currentUser?.uid;

  // Memantau status login.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Logout.
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
