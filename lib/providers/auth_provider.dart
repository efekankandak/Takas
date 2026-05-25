import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/user_model.dart';
import '../data/services/firebase_auth_service.dart';
import '../data/services/firestore_service.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, guest }

class AuthProvider extends ChangeNotifier {
  final FirebaseAuthService _authService = FirebaseAuthService();

  AuthStatus _status = AuthStatus.initial;
  UserModel? _user;
  String? _verificationId;
  String? _errorMessage;
  bool _isBiometricEnabled = false;
  final LocalAuthentication _localAuth = LocalAuthentication();

  AuthStatus get status => _status;
  UserModel? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isGuest => _status == AuthStatus.guest;
  bool get hasAccess =>
      _status == AuthStatus.authenticated || _status == AuthStatus.guest;
  bool get isBiometricEnabled => _isBiometricEnabled;

  AuthProvider() {
    _initBiometric();
    // Firebase auth state değişimlerini dinle
    _authService.authStateChanges.listen((firebaseUser) async {
      if (firebaseUser != null && _status != AuthStatus.authenticated) {
        // Oturum zaten açık (uygulama yeniden açıldı)
        try {
          _user = await _authService.fetchOrCreateUser(firebaseUser);
          _status = AuthStatus.authenticated;
        } catch (_) {
          _status = AuthStatus.unauthenticated;
        }
        notifyListeners();
      }
    });
  }

  Future<void> checkAuthState() async {
    final current = _authService.currentUser;
    if (current != null) {
      try {
        _user = await _authService.fetchOrCreateUser(current);
        _status = AuthStatus.authenticated;
      } catch (_) {
        _status = AuthStatus.unauthenticated;
      }
    } else {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  // ─── Email / Password ───────────────────────────────────────────────────────

  Future<bool> login(String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _user = await _authService.loginWithEmail(email, password);
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _authErrorMessage(e.code);
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Bağlantı hatası. Lütfen tekrar deneyin.';
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _user = await _authService.registerWithEmail(
        name: name,
        email: email,
        password: password,
        phone: phone,
      );
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _authErrorMessage(e.code);
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Bağlantı hatası. Lütfen tekrar deneyin.';
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  // ─── Google Sign-In ─────────────────────────────────────────────────────────

  Future<bool> signInWithGoogle() async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authService.signInWithGoogle();
      if (user == null) {
        // kullanıcı iptal etti
        _status = AuthStatus.unauthenticated;
        notifyListeners();
        return false;
      }
      _user = user;
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage = 'Google ile giriş başarısız.';
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  // ─── Guest ──────────────────────────────────────────────────────────────────

  void continueAsGuest() {
    _status = AuthStatus.guest;
    notifyListeners();
  }

  // ─── Logout ─────────────────────────────────────────────────────────────────

  Future<void> updateProfile(String name, String city, {String? phone, String? avatarUrl}) async {
    if (_user == null) return;
    try {
      final bool phoneChanged = phone != null && phone != _user!.phone && phone.trim().isNotEmpty;
      
      await FirestoreService().updateUser(_user!.id, {
        'name': name,
        'city': city,
        if (phone != null) 'phone': phone,
        if (phoneChanged) 'isPhoneVerified': false,
        if (avatarUrl != null) 'avatarUrl': avatarUrl,
      });

      // Local state güncelle
      _user = _user!.copyWith(
        name: name,
        city: city,
        phone: phone ?? _user!.phone,
        isPhoneVerified: phoneChanged ? false : _user!.isPhoneVerified,
        avatarUrl: avatarUrl ?? _user!.avatarUrl,
      );

      notifyListeners();
    } catch (e) {
      throw Exception('Profil güncellenemedi: $e');
    }
  }

  // ─── Verification ─────────────────────────────────────────────────────────

  Future<void> sendPhoneVerification({
    required String phoneNumber,
    required Function(String) onCodeSent,
    required Function(String) onError,
  }) async {
    try {
      String formattedPhone = phoneNumber;
      if (!formattedPhone.startsWith('+')) {
        if (formattedPhone.startsWith('0')) {
          formattedPhone = '+9$formattedPhone';
        } else {
          formattedPhone = '+90$formattedPhone';
        }
      }

      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: formattedPhone,
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Android cihazlarda otomatik doğrulama
          try {
            final user = FirebaseAuth.instance.currentUser;
            if (user != null) {
              try {
                await user.linkWithCredential(credential);
              } catch (e) {
                // Zaten bağlıysa hatayı yoksay
              }
            }
            await FirestoreService().updateUser(_user!.id, {'isPhoneVerified': true});
            _user = _user!.copyWith(isPhoneVerified: true);
            notifyListeners();
          } catch (e) {
            debugPrint('Otomatik doğrulama hatası: $e');
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          onError(e.message ?? 'SMS gönderilemedi. Numaranızı kontrol edin.');
        },
        codeSent: (String verificationId, int? resendToken) {
          _verificationId = verificationId;
          onCodeSent(verificationId);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
      );
    } catch (e) {
      onError('Bir hata oluştu: $e');
    }
  }

  Future<void> verifyPhoneCode(String smsCode) async {
    if (_verificationId == null) throw Exception('Doğrulama kimliği bulunamadı.');
    
    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: smsCode,
      );

      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        try {
          await user.linkWithCredential(credential);
        } on FirebaseAuthException catch (e) {
          if (e.code == 'provider-already-linked') {
            // Sorun yok
          } else if (e.code == 'credential-already-in-use') {
            throw Exception('Bu numara başka bir hesaba kayıtlı.');
          } else {
            throw Exception(e.message);
          }
        }
      }

      await FirestoreService().updateUser(_user!.id, {'isPhoneVerified': true});
      _user = _user!.copyWith(isPhoneVerified: true);
      notifyListeners();
    } catch (e) {
      throw Exception('Hatalı kod girdiniz.');
    }
  }

  Future<void> sendEmailVerificationLink() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
      }
    } catch (e) {
      throw Exception('E-posta gönderilemedi: $e');
    }
  }

  Future<void> checkEmailVerified() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await user.reload(); // Firebase'den güncel durumu al
      if (user.emailVerified) {
        await FirestoreService().updateUser(_user!.id, {'isEmailVerified': true});
        _user = _user!.copyWith(isEmailVerified: true);
        notifyListeners();
      } else {
        throw Exception('Henüz doğrulanmamış. Lütfen e-postanızı kontrol edin.');
      }
    }
  }

  // ─── Fake Verification (Yedek olarak kalsın) ──────────────────────────────
  Future<void> verifyContact(String type) async {
    if (_user == null) return;
    
    // Simüle edilmiş doğrulama süreci
    await Future.delayed(const Duration(seconds: 1));
    
    try {
      if (type == 'phone') {
        await FirestoreService().updateUser(_user!.id, {'isPhoneVerified': true});
        _user = _user!.copyWith(isPhoneVerified: true);
      } else if (type == 'email') {
        await FirestoreService().updateUser(_user!.id, {'isEmailVerified': true});
        _user = _user!.copyWith(isEmailVerified: true);
      }
      notifyListeners();
    } catch (e) {
      throw Exception('Doğrulama başarısız: $e');
    }
  }

  Future<void> logout() async {
    await _authService.signOut();
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  // ─── Helpers ────────────────────────────────────────────────────────────────

  String _authErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Bu e-posta ile kayıtlı kullanıcı bulunamadı.';
      case 'wrong-password':
        return 'Şifre hatalı.';
      case 'invalid-credential':
        return 'Bu e-postaya bağlı bir hesap bulunamadı veya şifreniz hatalı.';
      case 'email-already-in-use':
        return 'Bu e-posta zaten kullanımda.';
      case 'weak-password':
        return 'Şifre çok zayıf. En az 6 karakter kullanın.';
      case 'invalid-email':
        return 'Geçersiz e-posta adresi.';
      case 'too-many-requests':
        return 'Çok fazla deneme. Lütfen birkaç dakika bekleyin.';
      case 'network-request-failed':
        return 'İnternet bağlantısı yok.';
      default:
        return 'Bir hata oluştu: $code';
    }
  }
  // ─── Güvenlik (Şifre Sıfırlama & Hesap Silme) ─────────────────────────────

  Future<void> sendPasswordResetEmail([String? providedEmail]) async {
    final email = providedEmail ?? _authService.currentUser?.email;
    if (email == null || email.isEmpty) {
      throw Exception('E-posta adresi bulunamadı. Lütfen e-posta alanını doldurduğunuzdan emin olun.');
    }
    try {
      await _authService.sendPasswordResetEmail(email);
    } on FirebaseAuthException catch (e) {
      throw Exception(_authErrorMessage(e.code));
    } catch (e) {
      throw Exception('Şifre sıfırlama maili gönderilemedi: $e');
    }
  }

  Future<void> deleteAccount() async {
    _status = AuthStatus.loading;
    notifyListeners();
    try {
      if (_user != null) {
        await FirestoreService().deleteUser(_user!.id); // Delete from Firestore
      }
      await _authService.deleteAccount(); // Delete from Auth
      _user = null;
      _status = AuthStatus.unauthenticated;
    } catch (e) {
      _status = AuthStatus.authenticated;
      throw Exception('Hesap silinirken hata oluştu: $e\nLütfen çıkış yapıp tekrar giriş yapın ve hemen ardından tekrar deneyin.');
    } finally {
      notifyListeners();
    }
  }

  // ─── Biyometrik Doğrulama ──────────────────────────────────────────────────
  Future<void> _initBiometric() async {
    final prefs = await SharedPreferences.getInstance();
    _isBiometricEnabled = prefs.getBool('biometric_enabled') ?? false;
    notifyListeners();
  }

  Future<bool> toggleBiometric(bool enable) async {
    if (enable) {
      // Biyometrik donanım var mı kontrol et
      final canCheckBiometrics = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();
      if (!canCheckBiometrics || !isDeviceSupported) {
        throw Exception('Bu cihazda biyometrik doğrulama desteklenmiyor.');
      }
      
      // Kullanıcıdan onay iste
      final authenticated = await _localAuth.authenticate(
        localizedReason: 'Biyometrik girişi aktif etmek için onaylayın',
        options: const AuthenticationOptions(stickyAuth: true),
      );
      
      if (!authenticated) return false;
    }
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('biometric_enabled', enable);
    _isBiometricEnabled = enable;
    notifyListeners();
    return enable;
  }
}
