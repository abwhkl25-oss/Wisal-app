import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';
import 'package:uuid/uuid.dart';

class ChatService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  final _storage = FirebaseStorage.instance;
  String get uid => _auth.currentUser!.uid;

  Stream<QuerySnapshot<Map<String, dynamic>>> messages() => _db
      .collection('messages')
      .orderBy('createdAt', descending: true)
      .limit(100)
      .snapshots();

  Future<void> sendText(String text) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    await _db.collection('messages').add({
      'text': clean,
      'senderId': uid,
      'createdAt': FieldValue.serverTimestamp(),
      'kind': 'text',
    });
  }

  Future<void> sendFile(PlatformFile file) async {
    if (file.bytes == null && file.path == null) {
      throw Exception('تعذر قراءة الملف من الجهاز');
    }
    final id = const Uuid().v4();
    final ref = _storage.ref('chat_files/$uid/$id-${file.name}');
    UploadTask task;
    if (file.bytes != null) {
      task = ref.putData(file.bytes!);
    } else {
      throw Exception('يرجى اختيار الملف مع تحميل محتواه إلى الذاكرة');
    }
    final snapshot = await task;
    final url = await snapshot.ref.getDownloadURL();
    await _db.collection('messages').add({
      'text': file.name,
      'fileUrl': url,
      'fileName': file.name,
      'senderId': uid,
      'createdAt': FieldValue.serverTimestamp(),
      'kind': 'file',
    });
  }
}
