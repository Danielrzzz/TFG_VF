import 'package:cloud_firestore/cloud_firestore.dart';

/// Operaciones de perfil (metas y gustos) después del login.
abstract class UserProfiles {
  Future<bool> needsGoalsSelection(String uid);

  Future<void> saveGoals(String uid, List<String> goalIds);

  Future<List<String>> getInterests(String uid);

  Future<void> saveInterests(String uid, List<String> interestIds);
}

/// Lee y escribe el documento users/{uid} en Firestore.
/// Las contraseñas no se guardan aquí; eso lo hace Firebase Auth.
class UserProfileService implements UserProfiles {
  UserProfileService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  Future<Map<String, dynamic>?> getProfile(String uid) async {
    // Intentamos leer del servidor para no usar datos viejos de la caché.
    try {
      final serverSnap = await _users.doc(uid).get(
            const GetOptions(source: Source.server),
          );
      return serverSnap.data();
    } on FirebaseException {
      final snap = await _users.doc(uid).get();
      return snap.data();
    }
  }

  /// True si el perfil no tiene una lista de metas usable.
  /// Si falla la lectura, devolvemos true (mejor pedir metas otra vez).
  @override
  Future<bool> needsGoalsSelection(String uid) async {
    try {
      final data = await getProfile(uid);
      if (data == null) return true;
      if (!data.containsKey('goals')) return true;
      final goals = data['goals'];
      if (goals is! List) return true;
      return goals.isEmpty;
    } catch (_) {
      return true;
    }
  }

  /// Guarda las metas elegidas en users/{uid}.goals
  @override
  Future<void> saveGoals(String uid, List<String> goalIds) async {
    if (goalIds.isEmpty) {
      throw ArgumentError('Hay que elegir al menos una meta.');
    }
    await _users.doc(uid).update({
      'goals': goalIds,
      'goalsUpdatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<List<String>> getInterests(String uid) async {
    final data = await getProfile(uid);
    final interests = data?['interests'];
    if (interests is! List) return [];
    return interests.whereType<String>().toList();
  }

  @override
  Future<void> saveInterests(String uid, List<String> interestIds) async {
    await _users.doc(uid).update({
      'interests': interestIds.toSet().toList(),
      'interestsUpdatedAt': FieldValue.serverTimestamp(),
    });
  }
}
