import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'cloud_account_service.dart';

/// [AuthBackend] yang memakai Firebase Authentication. Sesi login disimpan
/// otomatis oleh Firebase (IndexedDB di web, penyimpanan aman di Android).
class FirebaseAuthBackend implements AuthBackend {
  FirebaseAuthBackend(this._auth);

  final FirebaseAuth _auth;

  @override
  Future<String?> currentUserId() async {
    // Di web, sesi tersimpan baru terbaca setelah status awal dikirim.
    final user = await _auth.authStateChanges().first;
    return user?.uid;
  }

  @override
  Future<String> signIn(String email, String password) => _run(() async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return credential.user!.uid;
  });

  @override
  Future<String> createUser(String email, String password) => _run(() async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return credential.user!.uid;
  });

  /// Akun baru dibuat lewat aplikasi Firebase kedua, sehingga admin yang
  /// sedang masuk tidak ikut keluar.
  @override
  Future<String> createOtherUser(String email, String password) =>
      _run(() async {
        final helper = await _helperApp();
        final auth = FirebaseAuth.instanceFor(app: helper);
        final credential = await auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        await auth.signOut();
        return credential.user!.uid;
      });

  Future<FirebaseApp> _helperApp() async {
    const name = 'pembuat-akun';
    for (final app in Firebase.apps) {
      if (app.name == name) return app;
    }
    return Firebase.initializeApp(name: name, options: _auth.app.options);
  }

  @override
  Future<void> sendPasswordReset(String email) =>
      _run(() => _auth.sendPasswordResetEmail(email: email));

  @override
  Future<void> deleteCurrentUser() async => _auth.currentUser?.delete();

  @override
  Future<void> signOut() => _auth.signOut();

  static Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseAuthException catch (error) {
      throw AuthBackendException(error.code);
    }
  }
}
