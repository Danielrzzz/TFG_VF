import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'auth_service.dart';

/// Implementación real de autenticación con Firebase Auth y Firestore.
class FirebaseAuthService implements AuthService {
  FirebaseAuthService({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
  })  : _auth = auth,
        _firestore = firestore;

  static final _usernamePattern = RegExp(r'^[a-zA-Z0-9_]{3,20}$');

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  /// Se completa cuando el perfil de Firestore ya está creado en el registro.
  ///
  /// createUserWithEmailAndPassword inicia sesión al momento; sin este tope
  /// el stream de auth puede emitir antes de que exista users/{uid}.
  Completer<void>? _signupProfileReady;

  /// Uid de la cuenta creada en esta sesión que aún no tiene metas.
  String? _pendingGoalsUid;

  /// True mientras createAccount controla qué sesión se publica.
  ///
  /// Ignoramos el evento crudo de Firebase y publicamos la sesión cuando
  /// el flag de metas y el documento de perfil ya están listos.
  bool _suppressAuthEmits = false;

  /// Emisiones extra de sesión (tras el registro) mezcladas en authStateChanges.
  final StreamController<AuthSession?> _forcedSessions =
      StreamController<AuthSession?>.broadcast();

  @override
  bool get hasPendingGoalsSelection => _pendingGoalsUid != null;

  @override
  void clearPendingGoalsSelection() {
    _pendingGoalsUid = null;
  }

  @override
  Stream<AuthSession?> get authStateChanges {
    // Juntamos el stream de Firebase con emisiones propias tras el registro.
    return Stream<AuthSession?>.multi((listener) {
      Future<void> publishFromUser(User? user) async {
        if (_suppressAuthEmits) return;

        if (user == null) {
          listener.add(null);
          return;
        }

        final gate = _signupProfileReady;
        if (gate != null && !gate.isCompleted) {
          await gate.future;
        }

        if (_suppressAuthEmits) return;

        final current = _auth.currentUser;
        if (current == null) {
          listener.add(null);
          return;
        }

        listener.add(_sessionFor(current));
      }

      final authSub = _auth.authStateChanges().listen(
            (user) => publishFromUser(user),
            onError: listener.addError,
          );
      final forcedSub = _forcedSessions.stream.listen(
        listener.add,
        onError: listener.addError,
      );

      listener.onCancel = () {
        authSub.cancel();
        forcedSub.cancel();
      };
    });
  }

  AuthSession _sessionFor(User user) {
    return AuthSession(
      uid: user.uid,
      username: user.displayName ?? _usernameFromEmail(user.email),
      pendingGoalsSelection: user.uid == _pendingGoalsUid,
    );
  }

  void _forceEmitCurrentSession() {
    final current = _auth.currentUser;
    if (_forcedSessions.isClosed) return;
    if (current == null) {
      _forcedSessions.add(null);
      return;
    }
    _forcedSessions.add(_sessionFor(current));
  }

  @override
  Future<void> createAccount({
    required String username,
    required String password,
  }) async {
    final normalizedUsername = _normalizeUsername(username);
    final gate = Completer<void>();
    _signupProfileReady = gate;
    _suppressAuthEmits = true;
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: _emailForUsername(normalizedUsername),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure('No se pudo crear la cuenta.');
      }

      // Marcamos antes de emitir sesión para que AuthGate no abra Inicio.
      _pendingGoalsUid = user.uid;

      try {
        await user.updateDisplayName(username.trim());
      } on FirebaseAuthException {
        // No es grave: el username queda en Firestore igual.
      }

      await _firestore.collection('users').doc(user.uid).set({
        'username': username.trim(),
        'usernameNormalized': normalizedUsername,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Lista de metas vacía para dejar claro que el onboarding no ha acabado
      // (sirve también en reinicios, no solo con el flag en memoria).
      await _firestore.collection('users').doc(user.uid).update({
        'goals': <String>[],
        'goalsUpdatedAt': FieldValue.serverTimestamp(),
      });
    } on AuthFailure {
      _pendingGoalsUid = null;
      rethrow;
    } on FirebaseAuthException catch (error) {
      _pendingGoalsUid = null;
      throw AuthFailure(_authErrorMessage(error));
    } on FirebaseException {
      _pendingGoalsUid = null;
      // Evitamos dejar un usuario de Auth sin perfil en Firestore.
      try {
        await _auth.currentUser?.delete();
      } catch (_) {
        await _auth.signOut();
      }
      throw const AuthFailure(
        'La cuenta se creó, pero no se pudo guardar el perfil en Firestore. '
        'Comprueba que la base de datos y sus reglas estén configuradas.',
      );
    } finally {
      if (!gate.isCompleted) {
        gate.complete();
      }
      if (identical(_signupProfileReady, gate)) {
        _signupProfileReady = null;
      }
      _suppressAuthEmits = false;
    }

    // Una sola emisión tras el registro con pendingGoalsSelection = true.
    _forceEmitCurrentSession();
  }

  @override
  Future<void> signIn({
    required String username,
    required String password,
  }) async {
    final normalizedUsername = _normalizeUsername(username);
    try {
      await _auth.signInWithEmailAndPassword(
        email: _emailForUsername(normalizedUsername),
        password: password,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_authErrorMessage(error));
    }
  }

  @override
  Future<void> signOut() async {
    _pendingGoalsUid = null;
    await _auth.signOut();
  }

  @override
  Future<void> deleteAccount({required String password}) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFailure('No hay una cuenta iniciada.');
    }

    final email = user.email;
    if (email == null) {
      throw const AuthFailure(
        'No se pudo verificar la cuenta. Cierra sesión e inténtalo de nuevo.',
      );
    }

    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: password),
      );
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_reauthenticationErrorMessage(error));
    }

    try {
      await _firestore.collection('users').doc(user.uid).delete();
    } on FirebaseException {
      throw const AuthFailure(
        'No se pudo borrar el perfil de Firestore; la cuenta sigue activa. '
        'Comprueba la conexión y las reglas de Firestore.',
      );
    }

    try {
      await user.delete();
      _pendingGoalsUid = null;
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(
        'El perfil se borró, pero no se pudo eliminar la cuenta. '
        '${_authErrorMessage(error)} Vuelve a intentarlo desde el perfil.',
      );
    }
  }

  String _normalizeUsername(String username) {
    final trimmedUsername = username.trim();
    if (!_usernamePattern.hasMatch(trimmedUsername)) {
      throw const AuthFailure(
        'El nombre de usuario debe tener entre 3 y 20 caracteres: '
        'letras, números o guion bajo.',
      );
    }
    return trimmedUsername.toLowerCase();
  }

  String _emailForUsername(String username) => '$username@users.origame.app';

  String _usernameFromEmail(String? email) {
    if (email == null) return 'Usuario';
    return email.split('@').first;
  }

  String _authErrorMessage(FirebaseAuthException error) {
    return switch (error.code) {
      'email-already-in-use' =>
        'Ese nombre de usuario ya está registrado. Usa Login, o elige otro nombre nuevo.',
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' =>
        'Nombre de usuario o contraseña incorrectos.',
      'weak-password' => 'La contraseña debe tener al menos 6 caracteres.',
      'too-many-requests' =>
        'Demasiados intentos. Espera un momento y vuelve a intentarlo.',
      'network-request-failed' =>
        'No se pudo conectar. Comprueba tu conexión e inténtalo de nuevo.',
      _ => 'No se pudo completar la autenticación (${error.code}).',
    };
  }

  String _reauthenticationErrorMessage(FirebaseAuthException error) {
    return switch (error.code) {
      'wrong-password' ||
      'invalid-credential' =>
        'La contraseña no es correcta.',
      'user-mismatch' ||
      'user-not-found' =>
        'No se pudo verificar esta cuenta. Vuelve a iniciar sesión.',
      'requires-recent-login' =>
        'Vuelve a iniciar sesión y después intenta eliminar la cuenta.',
      'too-many-requests' =>
        'Demasiados intentos. Espera un momento y vuelve a intentarlo.',
      'network-request-failed' =>
        'No se pudo conectar. Comprueba tu conexión e inténtalo de nuevo.',
      _ => 'No se pudo verificar la cuenta (${error.code}).',
    };
  }
}
