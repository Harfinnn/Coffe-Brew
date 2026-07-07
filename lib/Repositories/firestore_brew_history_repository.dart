import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreBrewHistoryRepository {
  static final _collection = FirebaseFirestore.instance.collection(
    'brew_histories',
  );

  static Future<QuerySnapshot<Map<String, dynamic>>> getAll() async {
    return await _collection.orderBy('createdAt', descending: true).get();
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> streamAll() {
    return _collection.orderBy('createdAt', descending: true).snapshots();
  }

  static Future<List<Map<String, dynamic>>> getAllData() async {
    final snapshot = await _collection.get();

    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  static Future<void> delete(String documentId) async {
    await _collection.doc(documentId).delete();
  }

  static Future<void> update({
    required String documentId,
    required int rating,
    required String notes,
  }) async {
    await _collection.doc(documentId).update({
      'rating': rating,
      'notes': notes,
    });
  }

  static Future<void> add({
    required String recipeName,
    required int coffee,
    required int water,
    required int rating,
    required String notes,
  }) async {
    await _collection.add({
      'recipeName': recipeName,
      'coffee': coffee,
      'water': water,
      'rating': rating,
      'notes': notes,
      'createdAt': Timestamp.now(),
    });
  }

  static Future<int> getTotalBrews() async {
    final snapshot = await _collection.get();

    return snapshot.docs.length;
  }

  static Future<Map<String, dynamic>?> getLatestBrew() async {
    final snapshot = await _collection
        .orderBy('createdAt', descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      return null;
    }

    return snapshot.docs.first.data();
  }
}
