import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/tutorial.dart';

/// Catálogo online de tutoriales (Firestore).
abstract class TutorialCatalog {
  Future<List<Tutorial>> loadAll();
}

/// Lee la colección `tutorials` de Firestore.
class FirestoreTutorialCatalog implements TutorialCatalog {
  FirestoreTutorialCatalog({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<List<Tutorial>> loadAll() async {
    final snap = await _firestore.collection('tutorials').get();
    final list = snap.docs
        .map((doc) => Tutorial.fromFirestore(doc.id, doc.data()))
        .toList();
    list.sort((a, b) => a.title.compareTo(b.title));
    return list;
  }
}

/// Catálogo fijo en memoria (tests o demo sin red).
class InMemoryTutorialCatalog implements TutorialCatalog {
  InMemoryTutorialCatalog(this._tutorials);

  final List<Tutorial> _tutorials;

  @override
  Future<List<Tutorial>> loadAll() async => List<Tutorial>.from(_tutorials);
}
