
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? verificationId;

  User? get currentUser => _auth.currentUser;

  Future<void> sendCode({
    required String phone,
    required Function(String) onCodeSent,
    required Function(String) onError,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phone,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (credential) async {
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: (error) {
        onError(error.message ?? 'تعذر إرسال الرمز');
      },
      codeSent: (id, token) {
        verificationId = id;
        onCodeSent(id);
      },
      codeAutoRetrievalTimeout: (id) {
        verificationId = id;
      },
    );
  }

  Future<UserCredential> verifyCode(String code) async {
    if (verificationId == null) {
      throw Exception('اطلب رمز التحقق أولاً');
    }

    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId!,
      smsCode: code,
    );

    return _auth.signInWithCredential(credential);
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
