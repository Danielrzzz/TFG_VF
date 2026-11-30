import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'models/tutorial.dart';
import 'screens/goals_selection_screen.dart';
import 'screens/interests_selection_screen.dart';
import 'screens/login_screen.dart';
import 'screens/tutorial_detail_screen.dart';
import 'screens/app_shell.dart';
import 'theme/app_theme.dart';
import 'services/auth_service.dart';
import 'services/firebase_auth_service.dart';
import 'services/offline_tutorial_store.dart';
import 'services/tutorial_catalog_service.dart';
import 'services/user_profile_service.dart';

/// Inicializa Firebase y arranca la aplicación con los servicios reales.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    OriGameApp(
      authService: FirebaseAuthService(
        auth: FirebaseAuth.instance,
        firestore: FirebaseFirestore.instance,
      ),
      profiles: UserProfileService(),
      offlineStore: JsonOfflineTutorialStore(),
      tutorialCatalog: FirestoreTutorialCatalog(),
    ),
  );
}

/// Widget raíz: conserva el tema y el progreso de la sesión actual.
class OriGameApp extends StatefulWidget {
  const OriGameApp({
    super.key,
    required this.authService,
    this.profiles,
    this.offlineStore,
    this.tutorialCatalog,
  });

  final AuthService authService;

  /// En los tests se puede pasar un fake; si no, usamos Firestore.
  final UserProfiles? profiles;

  /// En los tests se puede pasar la versión en memoria.
  final OfflineTutorialStore? offlineStore;

  /// Catálogo online (Firestore). En tests: InMemoryTutorialCatalog.
  final TutorialCatalog? tutorialCatalog;

  @override
  State<OriGameApp> createState() => _OriGameAppState();
}

class _OriGameAppState extends State<OriGameApp> {
  final Set<String> _savedIds = {};
  final Set<String> _completedTutorialIds = {};
  // Tutoriales leídos de los JSON descargados (con pasos incluidos).
  final Map<String, Tutorial> _downloadedTutorials = {};
  ThemeMode _themeMode = ThemeMode.system;
  String? _activeUid;
  late final Stream<AuthSession?> _authStateChanges =
      widget.authService.authStateChanges;
  late final UserProfiles _profiles = widget.profiles ?? UserProfileService();
  late final OfflineTutorialStore _offlineStore =
      widget.offlineStore ?? JsonOfflineTutorialStore();
  late final TutorialCatalog _tutorialCatalog =
      widget.tutorialCatalog ?? FirestoreTutorialCatalog();

  Set<String> get _downloadedIds => _downloadedTutorials.keys.toSet();

  List<Tutorial> get _downloadedList {
    final list = _downloadedTutorials.values.toList()
      ..sort((a, b) => a.title.compareTo(b.title));
    return list;
  }

  void _toggleSaved(Tutorial tutorial) {
    setState(() {
      if (!_savedIds.add(tutorial.id)) {
        _savedIds.remove(tutorial.id);
      }
    });
  }

  Future<void> _loadDownloadsForUid(String uid) async {
    final downloaded = await _offlineStore.loadAll(uid);
    if (!mounted || _activeUid != uid) return;
    setState(() {
      _downloadedTutorials
        ..clear()
        ..addAll(downloaded);
    });
  }

  Future<void> _downloadTutorial(Tutorial tutorial) async {
    final uid = _activeUid;
    if (uid == null) return;
    await _offlineStore.save(uid, tutorial);
    // Recargamos para coger la ruta local de la imagen si se pudo bajar.
    final all = await _offlineStore.loadAll(uid);
    if (!mounted || _activeUid != uid) return;
    setState(() {
      _downloadedTutorials
        ..clear()
        ..addAll(all);
    });
  }

  Future<void> _deleteDownload(Tutorial tutorial) async {
    final uid = _activeUid;
    if (uid == null) return;
    await _offlineStore.remove(uid, tutorial.id);
    if (!mounted || _activeUid != uid) return;
    setState(() => _downloadedTutorials.remove(tutorial.id));
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OriGame',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: StreamBuilder<AuthSession?>(
        stream: _authStateChanges,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'No se pudo comprobar la sesión: ${snapshot.error}',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final session = snapshot.data;
          final uid = session?.uid;
          // Si cambia el usuario, limpiamos el estado en memoria.
          if (uid != _activeUid) {
            _savedIds.clear();
            _completedTutorialIds.clear();
            _downloadedTutorials.clear();
            _activeUid = uid;
            if (uid != null) {
              // Cargamos las descargas de este usuario.
              _loadDownloadsForUid(uid);
            }
          }
          if (session == null) {
            return LoginScreen(authService: widget.authService);
          }

          // Key por uid para no reutilizar el AuthGate de otra cuenta.
          return AuthGate(
            key: ValueKey<String>(session.uid),
            session: session,
            authService: widget.authService,
            profiles: _profiles,
            tutorialCatalog: _tutorialCatalog,
            onLogout: widget.authService.signOut,
            themeMode: _themeMode,
            onThemeModeChanged: (mode) => setState(() => _themeMode = mode),
            savedIds: _savedIds,
            completedTutorialIds: _completedTutorialIds,
            downloadedTutorials: _downloadedList,
            onToggleSaved: _toggleSaved,
            onOpenTutorial: _openTutorial,
          );
        },
      ),
    );
  }

  void _openTutorial(BuildContext context, Tutorial tutorial) {
    // Si está descargado, abrimos la copia del JSON (con los pasos).
    final offlineCopy = _downloadedTutorials[tutorial.id] ?? tutorial;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TutorialDetailScreen(
          tutorial: offlineCopy,
          isSaved: _savedIds.contains(tutorial.id),
          isCompleted: _completedTutorialIds.contains(tutorial.id),
          isDownloaded: _downloadedIds.contains(tutorial.id),
          onToggleSaved: () => _toggleSaved(tutorial),
          onDownload: () => _downloadTutorial(tutorial),
          onDeleteDownload: () => _deleteDownload(tutorial),
          onComplete: () {
            setState(() => _completedTutorialIds.add(tutorial.id));
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }
}

/// Después del login: metas → catálogo Firestore → AppShell.
/// Decide si mostrar metas o la aplicación según el perfil del usuario.
class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    required this.session,
    required this.authService,
    required this.profiles,
    required this.tutorialCatalog,
    required this.onLogout,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.savedIds,
    required this.completedTutorialIds,
    required this.downloadedTutorials,
    required this.onToggleSaved,
    required this.onOpenTutorial,
  });

  final AuthSession session;
  final AuthService authService;
  final UserProfiles profiles;
  final TutorialCatalog tutorialCatalog;
  final Future<void> Function() onLogout;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final Set<String> savedIds;
  final Set<String> completedTutorialIds;
  final List<Tutorial> downloadedTutorials;
  final ValueChanged<Tutorial> onToggleSaved;
  final void Function(BuildContext, Tutorial) onOpenTutorial;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Future<bool> _needsGoals;
  late Future<List<String>> _interests;
  late Future<List<Tutorial>> _tutorials;

  // Flag del servicio: el de AuthSession se queda "viejo" hasta el siguiente evento.
  bool get _pendingSignupGoals => widget.authService.hasPendingGoalsSelection;

  @override
  void initState() {
    super.initState();
    _needsGoals = _resolveNeedsGoals();
    _interests = widget.profiles.getInterests(widget.session.uid);
    _tutorials = widget.tutorialCatalog.loadAll();
  }

  @override
  void didUpdateWidget(covariant AuthGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.session.uid != widget.session.uid ||
        oldWidget.session.pendingGoalsSelection !=
            widget.session.pendingGoalsSelection) {
      _needsGoals = _resolveNeedsGoals();
      _interests = widget.profiles.getInterests(widget.session.uid);
      _tutorials = widget.tutorialCatalog.loadAll();
    }
  }

  /// Si no estamos seguros de que haya metas, mostramos la pantalla de metas.
  Future<bool> _resolveNeedsGoals() async {
    if (widget.authService.hasPendingGoalsSelection) {
      return true;
    }
    return widget.profiles.needsGoalsSelection(widget.session.uid);
  }

  void _reloadGoalsCheck() {
    setState(() {
      _needsGoals = _resolveNeedsGoals();
    });
  }

  void _onGoalsCompleted() {
    widget.authService.clearPendingGoalsSelection();
    _reloadGoalsCheck();
  }

  @override
  Widget build(BuildContext context) {
    // Cuenta nueva: vamos directo a metas sin esperar a Firestore.
    if (_pendingSignupGoals) {
      return GoalsSelectionScreen(
        uid: widget.session.uid,
        profiles: widget.profiles,
        onCompleted: _onGoalsCompleted,
      );
    }

    return FutureBuilder<bool>(
      future: _needsGoals,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Solo saltamos metas si la respuesta es claramente false.
        final hasGoalsAlready = snapshot.data == false;
        if (!hasGoalsAlready) {
          return GoalsSelectionScreen(
            uid: widget.session.uid,
            profiles: widget.profiles,
            onCompleted: _onGoalsCompleted,
          );
        }

        return FutureBuilder<List<String>>(
          future: _interests,
          builder: (context, interestsSnapshot) {
            if (interestsSnapshot.connectionState != ConnectionState.done) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (interestsSnapshot.hasError) {
              return Scaffold(
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('No se pudieron cargar tus gustos.'),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () {
                            setState(() {
                              _interests = widget.profiles
                                  .getInterests(widget.session.uid);
                            });
                          },
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            // Cargamos el catálogo desde Firestore.
            return FutureBuilder<List<Tutorial>>(
              future: _tutorials,
              builder: (context, tutorialsSnapshot) {
                if (tutorialsSnapshot.connectionState !=
                    ConnectionState.done) {
                  return const Scaffold(
                    body: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text('Cargando tutoriales…'),
                        ],
                      ),
                    ),
                  );
                }
                if (tutorialsSnapshot.hasError) {
                  return Scaffold(
                    body: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'No se pudo cargar el catálogo de tutoriales.\n'
                              'Comprueba la conexión y que la colección '
                              '«tutorials» exista en Firestore.',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            FilledButton(
                              onPressed: () {
                                setState(() {
                                  _tutorials =
                                      widget.tutorialCatalog.loadAll();
                                });
                              },
                              child: const Text('Reintentar'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                final tutorials = tutorialsSnapshot.data ?? const [];
                return AppShell(
                  username: widget.session.username,
                  initialInterestIds: interestsSnapshot.data ?? const [],
                  themeMode: widget.themeMode,
                  onThemeModeChanged: widget.onThemeModeChanged,
                  onDeleteAccount: (password) =>
                      widget.authService.deleteAccount(password: password),
                  onLogout: widget.onLogout,
                  onEditInterests: (initialInterestIds) {
                    return Navigator.of(context).push<List<String>>(
                      MaterialPageRoute<List<String>>(
                        builder: (_) => InterestsSelectionScreen(
                          initialInterestIds: initialInterestIds,
                          onSave: (interestIds) => widget.profiles
                              .saveInterests(widget.session.uid, interestIds),
                        ),
                      ),
                    );
                  },
                  tutorials: tutorials,
                  savedIds: widget.savedIds,
                  completedTutorialIds: widget.completedTutorialIds,
                  downloadedTutorials: widget.downloadedTutorials,
                  onToggleSaved: widget.onToggleSaved,
                  onOpenTutorial: widget.onOpenTutorial,
                );
              },
            );
          },
        );
      },
    );
  }
}
