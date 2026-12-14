import 'package:firebase_auth/firebase_auth.dart';

class AuthUser {
  const AuthUser({required this.uid, required this.email});

  final String uid;
  final String email;

  factory AuthUser.fromFirebaseUser(User user) {
    return AuthUser(
      uid: user.uid,
      email: user.email ?? 'Pengguna PawPedia',
    );
  }
}

class AuthException implements Exception {
  const AuthException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}

class AuthService {
  AuthService({this.firebaseAuth});

  final FirebaseAuth? firebaseAuth;

  FirebaseAuth get _auth => firebaseAuth ?? FirebaseAuth.instance;

  Stream<AuthUser?> get authStateChanges {
    return _auth.authStateChanges().map(
      (user) => user != null ? AuthUser.fromFirebaseUser(user) : null,
    );
  }

  AuthUser? get currentUser {
    final user = _auth.currentUser;
    return user != null ? AuthUser.fromFirebaseUser(user) : null;
  }

  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthException('Gagal memuat data akun pengguna.');
      }
      return AuthUser.fromFirebaseUser(user);
    } on FirebaseAuthException catch (e) {
      throw AuthException(
        mapFirebaseErrorCode(e.code, rawMessage: e.message),
        code: e.code,
      );
    } on AuthException {
      rethrow;
    } catch (_) {
      throw const AuthException(
        'Terjadi kesalahan saat masuk. Periksa koneksi internet kamu.',
      );
    }
  }

  Future<AuthUser> register({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthException('Gagal membuat akun baru.');
      }
      return AuthUser.fromFirebaseUser(user);
    } on FirebaseAuthException catch (e) {
      throw AuthException(
        mapFirebaseErrorCode(e.code, rawMessage: e.message),
        code: e.code,
      );
    } on AuthException {
      rethrow;
    } catch (_) {
      throw const AuthException(
        'Terjadi kesalahan saat mendaftar. Periksa koneksi internet kamu.',
      );
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      throw AuthException(
        mapFirebaseErrorCode(e.code, rawMessage: e.message),
        code: e.code,
      );
    } catch (_) {
      throw const AuthException('Gagal keluar dari akun. Silakan coba lagi.');
    }
  }

  static String mapFirebaseErrorCode(String code, {String? rawMessage}) {
    switch (code) {
      case 'invalid-email':
        return 'Format alamat email tidak valid.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';
      case 'user-not-found':
        return 'Akun dengan email tersebut belum terdaftar.';
      case 'wrong-password':
      case 'invalid-credential':
      case 'INVALID_LOGIN_CREDENTIALS':
        return 'Email atau kata sandi salah. Silakan periksa kembali.';
      case 'email-already-in-use':
        return 'Email ini sudah terdaftar. Silakan masuk atau gunakan email lain.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah. Gunakan minimal 6 karakter.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan gagal. Tunggu sebentar lalu coba lagi.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet. Periksa jaringan kamu lalu coba lagi.';
      case 'operation-not-allowed':
        return 'Metode login email/kata sandi belum diaktifkan di Firebase.';
      default:
        if (rawMessage != null && rawMessage.trim().isNotEmpty) {
          return 'Autentikasi gagal ($code): ${rawMessage.trim()}';
        }
        return 'Autentikasi gagal ($code). Silakan coba lagi.';
    }
  }
}
