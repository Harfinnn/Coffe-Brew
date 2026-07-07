import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreRecipeRepository {
  static final _collection = FirebaseFirestore.instance.collection('recipes');

  static Stream<QuerySnapshot<Map<String, dynamic>>> streamAll() {
    return _collection.orderBy('createdAt', descending: true).snapshots();
  }

  static Future<void> add({
    required String name,
    required int coffee,
    required int water,
  }) async {
    await _collection.add({
      'name': name,
      'coffee': coffee,
      'water': water,
      'createdAt': Timestamp.now(),
    });
  }

  static Future<void> update({
    required String documentId,
    required String name,
    required int coffee,
    required int water,
  }) async {
    await _collection.doc(documentId).update({
      'name': name,
      'coffee': coffee,
      'water': water,
    });
  }

  static Future<void> delete(String documentId) async {
    await _collection.doc(documentId).delete();
  }
}
