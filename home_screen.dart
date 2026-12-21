import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../services/auth_service.dart';
import '../services/chat_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  final chat = ChatService();
  final text = TextEditingController();
  bool sending = false;

  Future<void> send() async {
    final value = text.text;
    text.clear();
    try { await chat.sendText(value); }
    catch (_) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر إرسال الرسالة'))); }
  }
  Future<void> attach() async {
    final result = await FilePicker.platform.pickFiles(withData: true);
    if (result == null) return;
    try {
      await chat.sendFile(result.files.single);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر إرسال الملف: $e')));
    }
  }
  @override
  void dispose() { text.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('وصال'), actions: [
      IconButton(onPressed: () => AuthService().signOut(), icon: const Icon(Icons.logout), tooltip: 'تسجيل الخروج'),
    ]),
    body: Column(children: [
      Expanded(child: StreamBuilder(
        stream: chat.messages(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text('تعذر تحميل الرسائل. تحقق من إعداد Firebase.'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) return const Center(child: Text('ابدأ أول محادثة في وصال'));
          return ListView.builder(reverse: true, itemCount: docs.length, itemBuilder: (context, i) {
            final m = docs[i].data();
            final mine = m['senderId'] == chat.uid;
            return Align(alignment: mine ? Alignment.centerLeft : Alignment.centerRight, child: Card(
              color: mine ? Theme.of(context).colorScheme.primaryContainer : null,
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Padding(padding: const EdgeInsets.all(12), child: Text((m['text'] ?? '').toString())),
            ));
          });
        },
      )),
      SafeArea(top: false, child: Padding(padding: const EdgeInsets.all(8), child: Row(children: [
        IconButton(onPressed: attach, icon: const Icon(Icons.attach_file)),
        Expanded(child: TextField(controller: text, minLines: 1, maxLines: 4, decoration: const InputDecoration(hintText: 'اكتب رسالة...', border: OutlineInputBorder()))),
        IconButton(onPressed: send, icon: const Icon(Icons.send, color: Color(0xFF087F6A))),
      ]))),
    ]),
  );
}
