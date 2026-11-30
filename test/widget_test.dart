import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:origame/main.dart';
import 'package:origame/data/interest_options.dart';
import 'package:origame/screens/goals_selection_screen.dart';
import 'package:origame/screens/interests_selection_screen.dart';
import 'package:origame/services/auth_service.dart';
import 'package:origame/services/offline_tutorial_store.dart';
import 'package:origame/services/tutorial_catalog_service.dart';
import 'package:origame/services/user_profile_service.dart';
import 'package:origame/theme/app_theme.dart';

import 'fixtures/test_tutorials.dart';

double _contrastRatio(Color foreground, Color background) {
  final luminance = [
    foreground.computeLuminance(),
    background.computeLuminance()
  ]..sort();
  return (luminance[1] + 0.05) / (luminance[0] + 0.05);
}

class _FakeAuthService implements AuthService {
  _FakeAuthService({
    AuthSession? session,
    this.pendingGoals = false,
  }) : _session = session;

  AuthSession? _session;
  bool pendingGoals;
  String? deletedPassword;
  final _authChanges = StreamController<AuthSession?>.broadcast(sync: true);

  @override
  bool get hasPendingGoalsSelection => pendingGoals;

  @override
  Stream<AuthSession?> get authStateChanges =>
      Stream<AuthSession?>.multi((controller) {
        controller.add(_session);
        final subscription = _authChanges.stream.listen(
          controller.add,
          onError: controller.addError,
        );
        controller.onCancel = subscription.cancel;
      });

  void switchSession(AuthSession? session) {
    _session = session;
    _authChanges.add(session);
  }

  Future<void> dispose() => _authChanges.close();

  @override
  void clearPendingGoalsSelection() {
    pendingGoals = false;
    final current = _session;
    if (current != null) {
      _session = AuthSession(
        uid: current.uid,
        username: current.username,
        pendingGoalsSelection: false,
      );
    }
  }

  @override
  Future<void> createAccount({
    required String username,
    required String password,
  }) async {}

  @override
  Future<void> signIn({
    required String username,
    required String password,
  }) async {}

  @override
  Future<void> signOut() async {}

  @override
  Future<void> deleteAccount({required String password}) async {
    deletedPassword = password;
  }
}

/// En los tests no usamos Firestore: fingimos que ya hay metas.
class _SkipGoalsProfiles implements UserProfiles {
  const _SkipGoalsProfiles();

  @override
  Future<bool> needsGoalsSelection(String uid) async => false;

  @override
  Future<void> saveGoals(String uid, List<String> goalIds) async {}

  @override
  Future<List<String>> getInterests(String uid) async => [];

  @override
  Future<void> saveInterests(String uid, List<String> interestIds) async {}
}

/// Cuenta nueva o perfil incompleto: todavía no hay metas.
class _NeedsGoalsProfiles implements UserProfiles {
  const _NeedsGoalsProfiles();

  @override
  Future<bool> needsGoalsSelection(String uid) async => true;

  @override
  Future<void> saveGoals(String uid, List<String> goalIds) async {}

  @override
  Future<List<String>> getInterests(String uid) async => [];

  @override
  Future<void> saveInterests(String uid, List<String> interestIds) async {}
}

/// Si falla la lectura del perfil, igual mostramos metas.
class _ThrowingGoalsProfiles implements UserProfiles {
  const _ThrowingGoalsProfiles();

  @override
  Future<bool> needsGoalsSelection(String uid) async {
    throw StateError('firestore unavailable');
  }

  @override
  Future<void> saveGoals(String uid, List<String> goalIds) async {}

  @override
  Future<List<String>> getInterests(String uid) async => [];

  @override
  Future<void> saveInterests(String uid, List<String> interestIds) async {}
}

/// Simula una lectura mala que dice que ya hay metas (cuando no).
class _FalseSkipGoalsProfiles implements UserProfiles {
  const _FalseSkipGoalsProfiles();

  @override
  Future<bool> needsGoalsSelection(String uid) async => false;

  @override
  Future<void> saveGoals(String uid, List<String> goalIds) async {}

  @override
  Future<List<String>> getInterests(String uid) async => [];

  @override
  Future<void> saveInterests(String uid, List<String> interestIds) async {}
}

class _MutableInterestsProfiles implements UserProfiles {
  final List<String> interests = [];

  @override
  Future<bool> needsGoalsSelection(String uid) async => false;

  @override
  Future<void> saveGoals(String uid, List<String> goalIds) async {}

  @override
  Future<List<String>> getInterests(String uid) async => [...interests];

  @override
  Future<void> saveInterests(String uid, List<String> interestIds) async {
    interests
      ..clear()
      ..addAll(interestIds);
  }
}

Widget _testApp({
  AuthService? authService,
  UserProfiles profiles = const _SkipGoalsProfiles(),
  OfflineTutorialStore? offlineStore,
  TutorialCatalog? tutorialCatalog,
}) {
  return OriGameApp(
    authService: authService ??
        _FakeAuthService(
          session: const AuthSession(uid: 'test-user', username: 'origami_fan'),
        ),
    profiles: profiles,
    offlineStore: offlineStore ?? InMemoryOfflineTutorialStore(),
    tutorialCatalog:
        tutorialCatalog ?? InMemoryTutorialCatalog(testTutorials),
  );
}

Future<void> _ensureVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Finder _homeScrollable() {
  return find
      .descendant(
        of: find.byType(CustomScrollView),
        matching: find.byType(Scrollable),
      )
      .first;
}

Future<void> _scrollHomeTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(finder, 300, scrollable: _homeScrollable());
  await tester.pumpAndSettle();
}

void main() {
  test('light theme action colors meet AA contrast with their labels', () {
    final scheme = AppTheme.light.colorScheme;
    expect(
      _contrastRatio(scheme.onPrimary, scheme.primary),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrastRatio(scheme.onSecondary, scheme.secondary),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrastRatio(scheme.onTertiary, scheme.tertiary),
      greaterThanOrEqualTo(4.5),
    );
  });

  testWidgets('layouts fit a narrow phone and a tablet', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final size in [const Size(320, 720), const Size(800, 1024)]) {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      await tester.pumpWidget(_testApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Ruta'));
      await tester.pumpAndSettle();
      expect(find.text('Aprende paso a paso'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Logros'));
      await tester.pumpAndSettle();
      expect(find.text('Primer pliegue'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('opens an origami tutorial and shows its folding steps',
      (tester) async {
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();

    expect(find.text('OriGame'), findsWidgets);
    expect(find.text('Aprende origami paso a paso'), findsOneWidget);
    await _scrollHomeTo(tester, find.byKey(const ValueKey('crane')));
    await tester.tap(find.byKey(const ValueKey('crane')));
    await tester.pumpAndSettle();

    expect(find.text('Pasos'), findsOneWidget);
    expect(
        find.textContaining(
            'Coloca el papel con el lado de color hacia abajo.'),
        findsOneWidget);
  });

  testWidgets('saved tutorials appear in the saved collection', (tester) async {
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();
    expect(find.text('Aprende origami paso a paso'), findsOneWidget);
    await _scrollHomeTo(tester, find.byKey(const ValueKey('crane')));
    expect(find.text('Grulla de papel'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('crane')),
        matching: find.byTooltip('Guardar tutorial'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Guardados'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tus tutoriales guardados'), findsOneWidget);
    await _scrollHomeTo(tester, find.text('Grulla de papel'));
    expect(find.text('Grulla de papel'), findsOneWidget);
  });

  testWidgets('tutorial instructions can be downloaded and removed offline',
      (tester) async {
    final store = InMemoryOfflineTutorialStore();
    await tester.pumpWidget(_testApp(offlineStore: store));
    await tester.pumpAndSettle();

    await _scrollHomeTo(tester, find.byKey(const ValueKey('crane')));
    await tester.tap(find.text('Grulla de papel'));
    await tester.pumpAndSettle();

    final downloadFinder = find.text('Descargar para usar sin conexión');
    expect(downloadFinder, findsOneWidget);
    await _ensureVisible(tester, downloadFinder);
    await tester.tap(downloadFinder);
    await tester.pumpAndSettle();

    final deleteFinder = find.text('Eliminar descarga');
    expect(deleteFinder, findsOneWidget);
    expect(find.text('Disponible sin conexión'), findsOneWidget);
    final saved = await store.loadAll('test-user');
    expect(saved.containsKey('crane'), isTrue);
    expect(saved['crane']!.steps, isNotEmpty);

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();

    final downloadedTab = find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Descargados'),
    );
    await tester.tap(downloadedTab);
    await tester.pumpAndSettle();
    await _ensureVisible(
      tester,
      find.byKey(const ValueKey('downloaded-crane')),
    );
    await tester.tap(find.text('Grulla de papel'));
    await tester.pumpAndSettle();

    expect(find.text('Pasos'), findsOneWidget);
    expect(
      find.textContaining('Coloca el papel con el lado de color hacia abajo.'),
      findsOneWidget,
    );
    expect(find.text('Eliminar descarga'), findsOneWidget);

    await _ensureVisible(tester, find.text('Eliminar descarga'));
    await tester.tap(find.text('Eliminar descarga'));
    await tester.pumpAndSettle();

    expect(find.text('Descargar para usar sin conexión'), findsOneWidget);
    expect((await store.loadAll('test-user')).containsKey('crane'), isFalse);

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.text('Todavía no hay descargas'), findsOneWidget);
  });

  testWidgets('la pestaña Descargados lista el JSON offline', (tester) async {
    final store = InMemoryOfflineTutorialStore();
    await tester.pumpWidget(_testApp(offlineStore: store));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Descargados'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Todavía no hay descargas'), findsOneWidget);

    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();
    await _scrollHomeTo(tester, find.byKey(const ValueKey('crane')));
    await tester.tap(find.text('Grulla de papel'));
    await tester.pumpAndSettle();
    await _ensureVisible(
      tester,
      find.text('Descargar para usar sin conexión'),
    );
    await tester.tap(find.text('Descargar para usar sin conexión'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Descargados'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Todavía no hay descargas'), findsNothing);
    expect(find.text('Descargados'), findsWidgets);
    expect(find.byKey(const ValueKey('downloaded-crane')), findsOneWidget);
    expect(find.text('Grulla de papel'), findsOneWidget);
  });

  testWidgets('saved tutorials are independent of selected interests',
      (tester) async {
    final profiles = _MutableInterestsProfiles();
    await tester.pumpWidget(_testApp(profiles: profiles));
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Mis gustos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Animales'));
    await tester.tap(find.text('Guardar gustos'));
    await tester.pumpAndSettle();

    await _scrollHomeTo(tester, find.byKey(const ValueKey('crane')));
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('crane')),
        matching: find.byTooltip('Guardar tutorial'),
      ),
    );
    await tester.pumpAndSettle();

    tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byType(CustomScrollView),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position
        .jumpTo(0);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Mis gustos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Animales'));
    await tester.tap(find.text('Flores'));
    await tester.tap(find.text('Guardar gustos'));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Guardados'),
      ),
    );
    await tester.pumpAndSettle();
    await _scrollHomeTo(tester, find.text('Grulla de papel'));
    expect(find.text('Grulla de papel'), findsOneWidget);
  });

  testWidgets('saved state is cleared when a different user signs in',
      (tester) async {
    final auth = _FakeAuthService(
      session: const AuthSession(uid: 'first-user', username: 'primero'),
    );
    addTearDown(auth.dispose);

    await tester.pumpWidget(_testApp(authService: auth));
    await tester.pumpAndSettle();
    await _scrollHomeTo(tester, find.byKey(const ValueKey('crane')));
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('crane')),
        matching: find.byTooltip('Guardar tutorial'),
      ),
    );
    await tester.pumpAndSettle();

    auth.switchSession(
      const AuthSession(uid: 'second-user', username: 'segundo'),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Guardados'),
      ),
    );
    await tester.pumpAndSettle();

    await _scrollHomeTo(tester, find.text('Todavía no has guardado nada.'));
    expect(find.text('Todavía no has guardado nada.'), findsOneWidget);
    expect(find.text('Grulla de papel'), findsNothing);
  });

  testWidgets('new users without goals see the goals selection screen',
      (tester) async {
    await tester.pumpWidget(
      _testApp(profiles: const _NeedsGoalsProfiles()),
    );
    await tester.pumpAndSettle();

    expect(find.byType(GoalsSelectionScreen), findsOneWidget);
    expect(find.text('Tus metas'), findsOneWidget);
    expect(find.text('Aprende origami paso a paso'), findsNothing);
  });

  testWidgets('goals gate fails open when the profile read errors',
      (tester) async {
    await tester.pumpWidget(
      _testApp(profiles: const _ThrowingGoalsProfiles()),
    );
    await tester.pumpAndSettle();

    expect(find.byType(GoalsSelectionScreen), findsOneWidget);
    expect(find.text('Tus metas'), findsOneWidget);
  });

  testWidgets(
      'fresh sign-up pending flag forces goals even if profile check says skip',
      (tester) async {
    await tester.pumpWidget(
      _testApp(
        authService: _FakeAuthService(
          session: const AuthSession(
            uid: 'brand-new',
            username: 'nuevo_user',
            pendingGoalsSelection: true,
          ),
          pendingGoals: true,
        ),
        profiles: const _FalseSkipGoalsProfiles(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(GoalsSelectionScreen), findsOneWidget);
    expect(find.text('Tus metas'), findsOneWidget);
    expect(find.text('Aprende origami paso a paso'), findsNothing);
  });

  testWidgets('AuthGate is the post-auth router', (tester) async {
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();
    expect(find.byType(AuthGate), findsOneWidget);
  });

  testWidgets('navigation opens the learning path and achievements',
      (tester) async {
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ruta'));
    await tester.pumpAndSettle();
    expect(find.text('Ruta de aprendizaje'), findsOneWidget);
    expect(find.text('Aprende paso a paso'), findsOneWidget);

    await tester.tap(find.text('Logros'));
    await tester.pumpAndSettle();
    expect(find.text('Tus logros'), findsOneWidget);
    expect(find.text('Primer pliegue'), findsOneWidget);
  });

  testWidgets('completing a tutorial updates learning progress',
      (tester) async {
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();

    await _scrollHomeTo(tester, find.byKey(const ValueKey('crane')));
    await tester.tap(find.byKey(const ValueKey('crane')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terminé este origami'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ruta'));
    await tester.pumpAndSettle();
    expect(
      find.text('Tutoriales completados: 1 de ${testTutorials.length}'),
      findsOneWidget,
    );
  });

  testWidgets('profile can switch to dark mode', (tester) async {
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
  });

  testWidgets(
      'service pending flag forces goals even when session snapshot is stale',
      (tester) async {
    await tester.pumpWidget(
      _testApp(
        authService: _FakeAuthService(
          session: const AuthSession(
            uid: 'brand-new-sync',
            username: 'nuevo_sync',
            pendingGoalsSelection: false,
          ),
          pendingGoals: true,
        ),
        profiles: const _FalseSkipGoalsProfiles(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(GoalsSelectionScreen), findsOneWidget);
    expect(find.text('Tus metas'), findsOneWidget);
    expect(find.text('Aprende origami paso a paso'), findsNothing);
  });

  testWidgets('welcome screen offers register and login choices',
      (tester) async {
    await tester.pumpWidget(
      OriGameApp(
        authService: _FakeAuthService(),
        profiles: const _SkipGoalsProfiles(),
        offlineStore: InMemoryOfflineTutorialStore(),
        tutorialCatalog: InMemoryTutorialCatalog(testTutorials),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('¡Bienvenido!'), findsOneWidget);
    expect(find.text('Regístrate'), findsOneWidget);
    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(find.text('Nombre de usuario'), findsNothing);

    await tester.tap(find.text('Regístrate'));
    await tester.pumpAndSettle();

    expect(find.text('Crear cuenta'), findsOneWidget);
    expect(
      find.textContaining('Después elegirás tus metas'),
      findsOneWidget,
    );
    expect(find.text('Nombre de usuario'), findsOneWidget);
  });

  testWidgets('profile requires confirmation before deleting account',
      (tester) async {
    final authService = _FakeAuthService(
      session: const AuthSession(uid: 'profile-user', username: 'origami_fan'),
    );
    await tester.pumpWidget(_testApp(authService: authService));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Eliminar cuenta'), findsOneWidget);

    await tester.tap(find.text('Eliminar cuenta'));
    await tester.pumpAndSettle();
    expect(find.text('¿Eliminar cuenta?'), findsOneWidget);
    expect(authService.deletedPassword, isNull);

    await tester.enterText(find.byType(TextField), 'test-password');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Eliminar cuenta'));
    await tester.pumpAndSettle();

    expect(authService.deletedPassword, 'test-password');
    expect(find.text('¿Eliminar cuenta?'), findsNothing);
    expect(find.text('Perfil'), findsNothing);
    expect(find.text('Aprende origami paso a paso'), findsOneWidget);
  });

  testWidgets('interest choices are saved and filter home tutorials',
      (tester) async {
    final profiles = _MutableInterestsProfiles();
    await tester.pumpWidget(_testApp(profiles: profiles));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mis gustos'));
    await tester.pumpAndSettle();
    expect(find.byType(InterestsSelectionScreen), findsOneWidget);
    for (final option in interestOptions) {
      expect(find.text(option.title), findsOneWidget);
    }

    await tester.tap(find.text('Animales'));
    await tester.tap(find.text('Flores'));
    await tester.tap(find.text('Guardar gustos'));
    await tester.pumpAndSettle();

    expect(profiles.interests, containsAll(['animals', 'flowers']));
    expect(find.text('4 disponibles'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('crane')),
      300,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Grulla de papel'), findsOneWidget);
    await _ensureVisible(tester, find.text('Tulipán sencillo'));
    expect(find.text('Tulipán sencillo'), findsOneWidget);
    expect(find.text('Barquito'), findsNothing);
  });

  testWidgets('Dinosaurios muestra dos tutoriales del catálogo', (tester) async {
    final profiles = _MutableInterestsProfiles();
    await tester.pumpWidget(_testApp(profiles: profiles));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mis gustos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dinosaurios'));
    await tester.tap(find.text('Guardar gustos'));
    await tester.pumpAndSettle();

    expect(find.text('2 disponibles'), findsOneWidget);
    await _scrollHomeTo(tester, find.byKey(const ValueKey('dino_trex')));
    expect(find.text('Tiranosaurio sencillo'), findsOneWidget);
    expect(find.text('Grulla de papel'), findsNothing);
  });
}

