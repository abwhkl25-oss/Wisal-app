
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService auth = AuthService();
  final phoneController = TextEditingController();
  final codeController = TextEditingController();

  bool codeSent = false;
  bool loading = false;
  String message = '';

  Future<void> sendCode() async {
    setState(() {
      loading = true;
      message = '';
    });

    await auth.sendCode(
      phone: phoneController.text.trim(),
      onCodeSent: (_) {
        if (!mounted) return;
        setState(() {
          codeSent = true;
          loading = false;
          message = 'تم إرسال رمز التحقق';
        });
      },
      onError: (error) {
        if (!mounted) return;
        setState(() {
          loading = false;
          message = error;
        });
      },
    );
  }

  Future<void> verifyCode() async {
    setState(() => loading = true);

    try {
      await auth.verifyCode(codeController.text.trim());

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const HomeScreen(),
        ),
      );
    } catch (e) {
      setState(() {
        loading = false;
        message = 'رمز التحقق غير صحيح أو انتهت صلاحيته';
      });
    }
  }

  @override
  void dispose() {
    phoneController.dispose();
    codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.chat_bubble,
                  size: 75,
                  color: Color(0xFF087E70),
                ),
                const SizedBox(height: 15),
                const Text(
                  'وصال WISAL',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 30),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'رقم الهاتف مع مفتاح الدولة',
                    hintText: '+9665XXXXXXXX',
                    border: OutlineInputBorder(),
                  ),
                ),
                if (codeSent) ...[
                  const SizedBox(height: 15),
                  TextField(
                    controller: codeController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'رمز التحقق',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: loading
                        ? null
                        : codeSent ? verifyCode : sendCode,
                    child: Text(
                      loading
                          ? 'يرجى الانتظار...'
                          : codeSent
                              ? 'تأكيد الرمز'
                              : 'إرسال رمز التحقق',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(message),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
