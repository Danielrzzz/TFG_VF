import 'package:flutter/material.dart';

import '../models/tutorial.dart';
import 'achievements_screen.dart';
import 'downloaded_tutorials_screen.dart';
import 'home_screen.dart';
import 'learning_path_screen.dart';
import 'profile_screen.dart';

/// Pantalla principal después del onboarding.
///
/// Mantiene la barra inferior y decide qué apartado se muestra en cada pestaña.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.username,
    required this.initialInterestIds,
    required this.onEditInterests,
    required this.onLogout,
    required this.onDeleteAccount,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.tutorials,
    required this.savedIds,
    required this.completedTutorialIds,
    required this.downloadedTutorials,
    required this.onToggleSaved,
    required this.onOpenTutorial,
  });

  final String username;
  final List<String> initialInterestIds;
  final Future<List<String>?> Function(List<String>) onEditInterests;
  final Future<void> Function() onLogout;
  final Future<void> Function(String) onDeleteAccount;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final List<Tutorial> tutorials;
  final Set<String> savedIds;
  final Set<String> completedTutorialIds;
  final List<Tutorial> downloadedTutorials;
  final ValueChanged<Tutorial> onToggleSaved;
  final void Function(BuildContext, Tutorial) onOpenTutorial;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  // Índice de la pestaña seleccionada en la barra inferior.
  int _selectedIndex = 0;

  Set<String> get _downloadedIds =>
      widget.downloadedTutorials.map((tutorial) => tutorial.id).toSet();

  Widget _home({required bool saved}) {
    return HomeScreen(
      key: ValueKey(saved ? 'saved-home' : 'explore-home'),
      username: widget.username,
      isSavedTab: saved,
      initialInterestIds: widget.initialInterestIds,
      onEditInterests: widget.onEditInterests,
      onOpenProfile: _openProfile,
      onOpenLearningPath: () => setState(() => _selectedIndex = 1),
      onLogout: widget.onLogout,
      tutorials: widget.tutorials,
      savedIds: widget.savedIds,
      downloadedIds: _downloadedIds,
      onToggleSaved: widget.onToggleSaved,
      onOpenTutorial: widget.onOpenTutorial,
    );
  }

  List<Widget> get _pages => [
        _home(saved: false),
        LearningPathScreen(
          tutorials: widget.tutorials,
          completedTutorialIds: widget.completedTutorialIds,
          onOpenTutorial: _openTutorial,
        ),
        AchievementsScreen(
          completedCount: widget.completedTutorialIds.length,
          savedCount: widget.savedIds.length,
          tutorialCount: widget.tutorials.length,
        ),
        _home(saved: true),
        DownloadedTutorialsScreen(
          downloadedTutorials: widget.downloadedTutorials,
          savedIds: widget.savedIds,
          onToggleSaved: widget.onToggleSaved,
          onOpenTutorial: widget.onOpenTutorial,
        ),
      ];

  void _openTutorial(Tutorial tutorial) {
    widget.onOpenTutorial(context, tutorial);
  }

  void _openProfile() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfileScreen(
          username: widget.username,
          themeMode: widget.themeMode,
          onThemeModeChanged: widget.onThemeModeChanged,
          onDeleteAccount: (password) => widget.onDeleteAccount(password),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = _pages;
    return Scaffold(
      // IndexedStack conserva la búsqueda y los filtros al cambiar de pestaña.
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.route_outlined),
            selectedIcon: Icon(Icons.route_rounded),
            label: 'Ruta',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events_rounded),
            label: 'Logros',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmarks_outlined),
            selectedIcon: Icon(Icons.bookmarks_rounded),
            label: 'Guardados',
          ),
          NavigationDestination(
            icon: Icon(Icons.download_for_offline_outlined),
            selectedIcon: Icon(Icons.download_for_offline_rounded),
            label: 'Descargados',
          ),
        ],
      ),
    );
  }
}
