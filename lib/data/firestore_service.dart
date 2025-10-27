import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/book.dart';

class FirestoreService {
  FirestoreService._();
  static final FirestoreService instance = FirestoreService._();

  // Lazy getter to avoid accessing Firestore before Firebase.initializeApp
  CollectionReference<Map<String, dynamic>> get _col =>
      FirebaseFirestore.instance.collection('books');

  Stream<List<Book>> watchBooks() {
    return _col.orderBy('titulo').snapshots().map(
      (snap) => snap.docs.map((d) => Book.fromDoc(d.data(), d.id)).toList(),
    );
  }

  Future<List<Book>> getAllBooks() async {
    final snap = await _col.orderBy('titulo').get();
    return snap.docs.map((d) => Book.fromDoc(d.data(), d.id)).toList();
  }

  Future<String> insertBook(Book book) async {
    print('[insertBook] trying: ${book.toMap()}');
    try {
      final ref = await _col.add(book.toMap());
      print('[insertBook] OK id=${ref.id}');
      return ref.id;
    } catch (e, st) {
      print('[insertBook] ERROR: $e');
      print(st);
      rethrow;
    }
  }

  Future<void> updateBook(Book book) async {
    if (book.id == null) {
      print('[updateBook] ERROR: id is null');
      return;
    }
    await _col.doc(book.id).update(book.toMap());
    print('[updateBook] OK id=${book.id}');
  }

  Future<void> deleteBook(String id) async {
    await _col.doc(id).delete();
    print('[deleteBook] OK id=$id');
  }
}
