/// Información mínima de la persona que tiene una sesión abierta.
class AuthSession {
  const AuthSession({
    required this.uid,
    required this.username,
    this.pendingGoalsSelection = false,
  });

  final String uid;
  final String username;

  /// True si la cuenta se acaba de crear y todavía no ha elegido metas.
  final bool pendingGoalsSelection;
}

/// Contrato de autenticación; permite sustituir Firebase por un fake en tests.
abstract class AuthService {
  Stream<AuthSession?> get authStateChanges;

  /// Igual que pendingGoalsSelection, pero se puede limpiar al guardar metas.
  bool get hasPendingGoalsSelection;

  Future<void> createAccount({
    required String username,
    required String password,
  });

  Future<void> signIn({
    required String username,
    required String password,
  });

  Future<void> signOut();

  Future<void> deleteAccount({required String password});

  /// Llamar cuando el usuario ya ha guardado sus metas.
  void clearPendingGoalsSelection();
}

/// Error de autenticación con un mensaje sencillo para la interfaz.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}
