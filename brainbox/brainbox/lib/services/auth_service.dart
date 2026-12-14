import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Firebase Authentication-ды орап тұратын қызмет.
class AuthService {
  /// main.dart ішінде Firebase сәтті іске қосылса true болады.
  static bool ready = false;

  static FirebaseAuth get _a {
    if (!ready) {
      throw StateError(
          'Firebase бапталмаған. README.md ішіндегі "Firebase" бөлімін орындаңыз.');
    }
    return FirebaseAuth.instance;
  }

  static User? get user => ready ? FirebaseAuth.instance.currentUser : null;

  static String get displayName {
    final u = user;
    if (u == null) return 'Қонақ';
    if (u.displayName != null && u.displayName!.isNotEmpty) {
      return u.displayName!;
    }
    if (u.email != null) return u.email!.split('@').first;
    return u.phoneNumber ?? 'Қолданушы';
  }

  static String get email => user?.email ?? user?.phoneNumber ?? '';

  static Future<void> signUp(String name, String email, String pass) async {
    final c = await _a.createUserWithEmailAndPassword(
        email: email.trim(), password: pass);
    await c.user?.updateDisplayName(name.trim());
    try {
      await c.user?.sendEmailVerification();
    } catch (_) {}
  }

  static Future<void> signIn(String email, String pass) async {
    await _a.signInWithEmailAndPassword(email: email.trim(), password: pass);
  }

  static Future<void> signInGoogle() async {
    await _a.signInWithProvider(GoogleAuthProvider());
  }

  static Future<void> signInFacebook() async {
    await _a.signInWithProvider(FacebookAuthProvider());
  }

  // ---- Телефон ----
  static ConfirmationResult? _web;
  static String? _verificationId;

  static Future<void> sendSms(
    String phone, {
    required VoidCallback onSent,
    required void Function(String) onError,
  }) async {
    try {
      if (kIsWeb) {
        _web = await _a.signInWithPhoneNumber(phone);
        onSent();
      } else {
        await _a.verifyPhoneNumber(
          phoneNumber: phone,
          verificationCompleted: (cred) async {
            await _a.signInWithCredential(cred);
          },
          verificationFailed: (e) => onError(message(e)),
          codeSent: (id, _) {
            _verificationId = id;
            onSent();
          },
          codeAutoRetrievalTimeout: (id) => _verificationId = id,
        );
      }
    } catch (e) {
      onError(message(e));
    }
  }

  static Future<void> confirmSms(String code) async {
    if (kIsWeb) {
      await _web!.confirm(code);
    } else {
      final cred = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: code,
      );
      await _a.signInWithCredential(cred);
    }
  }

  // ---- Құпиясөз ----
  static Future<void> resetPassword(String email) =>
      _a.sendPasswordResetEmail(email: email.trim());

  static Future<void> changePassword(String newPass) async {
    final u = _a.currentUser;
    if (u == null) throw StateError('Алдымен аккаунтқа кіріңіз.');
    await u.updatePassword(newPass);
  }

  static Future<void> updateName(String name) async {
    await _a.currentUser?.updateDisplayName(name.trim());
    await _a.currentUser?.reload();
  }

  static Future<void> signOut() async {
    if (ready) await FirebaseAuth.instance.signOut();
  }

  /// Қатені қазақша мәтінге айналдырады.
  static String message(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-email':
          return 'Электрондық пошта дұрыс емес.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Пошта немесе құпиясөз қате.';
        case 'email-already-in-use':
          return 'Бұл пошта тіркелген. "Кіру" бөліміне өтіңіз.';
        case 'weak-password':
          return 'Құпиясөз тым әлсіз (кемінде 6 символ).';
        case 'too-many-requests':
          return 'Тым көп әрекет. Сәл күте тұрыңыз.';
        case 'network-request-failed':
          return 'Интернет байланысы жоқ.';
        case 'invalid-phone-number':
          return 'Телефон нөмірі дұрыс емес. Мысалы: +77011234567';
        case 'invalid-verification-code':
          return 'Растау коды қате.';
        case 'requires-recent-login':
          return 'Қауіпсіздік үшін аккаунттан шығып, қайта кіріңіз.';
        case 'popup-closed-by-user':
        case 'canceled':
          return 'Кіру тоқтатылды.';
        default:
          return e.message ?? 'Қате: ${e.code}';
      }
    }
    if (e is StateError) return e.message;
    return e.toString();
  }
}
