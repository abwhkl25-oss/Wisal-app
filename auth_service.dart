import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  Stream<User?> get authState => _auth.authStateChanges();

  Future<void> sendCode({
    required String phone,
    required void Function(String verificationId) onCodeSent,
    required void Function(String message) onError,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phone,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (credential) async {
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: (e) => onError(e.message ?? 'تعذر إرسال رمز التحقق'),
      codeSent: (id, _) => onCodeSent(id),
      codeAutoRetrievalTimeout: onCodeSent,
    );
  }

  Future<void> verifyCode(String id, String code) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: id,
      smsCode: code,
    );
    await _auth.signInWithCredential(credential);
  }

  Future<void> signOut() => _auth.signOut();
}
