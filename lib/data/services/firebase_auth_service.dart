import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ─── Email / Password ───────────────────────────────────────────────────────

  Future<UserModel> loginWithEmail(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return fetchOrCreateUser(cred.user!);
  }

  Future<UserModel> registerWithEmail({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await cred.user!.updateDisplayName(name);

    final user = UserModel(
      id: cred.user!.uid,
      name: name,
      email: email,
      phone: phone,
      city: '',
      createdAt: DateTime.now(),
    );

    // Firestore'a kaydet
    await _db.collection('users').doc(user.id).set(user.toJson());
    return user;
  }

  // ─── Google Sign-In ─────────────────────────────────────────────────────────

  Future<UserModel?> signInWithGoogle() async {
    final googleAccount = await _googleSignIn.signIn();
    if (googleAccount == null) return null; // kullanıcı iptal etti

    final googleAuth = await googleAccount.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final cred = await _auth.signInWithCredential(credential);
    return fetchOrCreateUser(cred.user!);
  }

  // ─── Reset Password ────────────────────────────────────────────────────────
  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // ─── Delete Account ────────────────────────────────────────────────────────
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user != null) {
      await user.delete();
    } else {
      throw Exception('Silinecek kullanıcı bulunamadı.');
    }
  }

  // ─── Oturumu Kapat ────────────────────────────────────────────────────────────────

  /// Firestore'dan kullanıcıyı çek, yoksa oluştur
  Future<UserModel> fetchOrCreateUser(User firebaseUser) async {
    final doc = await _db.collection('users').doc(firebaseUser.uid).get();

    if (doc.exists) {
      return UserModel.fromJson({'id': doc.id, ...doc.data()!});
    }

    // İlk kez giriş (Google ile vb.)
    final user = UserModel(
      id: firebaseUser.uid,
      name: firebaseUser.displayName ?? 'Kullanıcı',
      email: firebaseUser.email ?? '',
      avatarUrl: firebaseUser.photoURL,
      city: '',
      createdAt: DateTime.now(),
    );
    await _db.collection('users').doc(user.id).set(user.toJson());
    return user;
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}
