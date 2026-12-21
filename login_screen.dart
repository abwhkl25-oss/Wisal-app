import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  final phone = TextEditingController();
  final code = TextEditingController();
  final auth = AuthService();
  String? verificationId;
  bool busy = false;
  String? error;

  Future<void> requestCode() async {
    setState(() { busy = true; error = null; });
    await auth.sendCode(
      phone: phone.text.trim(),
      onCodeSent: (id) { if (mounted) setState(() { verificationId = id; busy = false; }); },
      onError: (message) { if (mounted) setState(() { error = message; busy = false; }); },
    );
  }
  Future<void> verify() async {
    setState(() { busy = true; error = null; });
    try { await auth.verifyCode(verificationId!, code.text.trim()); }
    catch (e) { setState(() => error = 'رمز التحقق غير صحيح أو انتهت صلاحيته'); }
    finally { if (mounted) setState(() => busy = false); }
  }
  @override
  void dispose() { phone.dispose(); code.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: Column(
      children: [
        const Icon(Icons.mark_chat_unread_rounded, size: 72, color: Color(0xFF087F6A)),
        const SizedBox(height: 12),
        const Text('أهلاً بك في وصال', style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('تواصل مع من تحب'),
        const SizedBox(height: 28),
        if (verificationId == null) ...[
          TextField(controller: phone, keyboardType: TextInputType.phone, textDirection: TextDirection.ltr, decoration: const InputDecoration(labelText: 'رقم الهاتف مع مفتاح الدولة', hintText: '+9665XXXXXXXX', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          FilledButton(onPressed: busy ? null : requestCode, child: const Text('إرسال رمز التحقق')),
        ] else ...[
          TextField(controller: code, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'رمز التحقق', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          FilledButton(onPressed: busy ? null : verify, child: const Text('تأكيد الرمز')),
        ],
        if (busy) const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()),
        if (error != null) Padding(padding: const EdgeInsets.all(12), child: Text(error!, style: const TextStyle(color: Colors.red))),
      ],
    )))),
  );
}
