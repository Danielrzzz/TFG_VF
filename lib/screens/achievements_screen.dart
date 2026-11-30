import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/responsive.dart';

/// Calcula y muestra los logros a partir del progreso de la sesión actual.
class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({
    super.key,
    required this.completedCount,
    required this.savedCount,
    required this.tutorialCount,
  });

  final int completedCount;
  final int savedCount;
  final int tutorialCount;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final allTutorialsTarget = tutorialCount == 0 ? 1 : tutorialCount;
    final achievements = [
      _Achievement(
        title: 'Primer pliegue',
        description: 'Completa tu primer tutorial.',
        icon: Icons.waving_hand_rounded,
        progress: completedCount.clamp(0, 1),
        target: 1,
        color: colors.tertiary,
      ),
      _Achievement(
        title: 'Manos curiosas',
        description: 'Completa tres figuras.',
        icon: Icons.auto_awesome_rounded,
        progress: completedCount.clamp(0, 3),
        target: 3,
        color: colors.primary,
      ),
      _Achievement(
        title: 'Colección de papel',
        description: 'Guarda tres tutoriales para después.',
        icon: Icons.bookmarks_rounded,
        progress: savedCount.clamp(0, 3),
        target: 3,
        color: colors.secondary,
      ),
      _Achievement(
        title: 'Maestría serena',
        description: 'Completa todos los tutoriales disponibles.',
        icon: Icons.workspace_premium_rounded,
        progress: completedCount.clamp(0, allTutorialsTarget),
        target: allTutorialsTarget,
        color: colors.primary,
      ),
    ];
    final unlocked = achievements.where((item) => item.isUnlocked).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Logros')),
      body: constrainReadingWidth(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Text(
              'Tus logros',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '$unlocked de ${achievements.length} logros conseguidos',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            for (final achievement in achievements)
              Card(
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          achievement.icon,
                          color: achievement.color,
                        ),
                        title: Text(achievement.title),
                        subtitle: Text(achievement.description),
                        trailing: achievement.isUnlocked
                            ? Icon(Icons.check_circle, color: colors.primary)
                            : null,
                      ),
                      Semantics(
                        label: 'Progreso: ${achievement.title}',
                        value:
                            '${achievement.progress} de ${achievement.target}',
                        child: LinearProgressIndicator(
                          value: achievement.progress / achievement.target,
                          color: achievement.color,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Datos necesarios para pintar un logro y calcular si está desbloqueado.
class _Achievement {
  const _Achievement({
    required this.title,
    required this.description,
    required this.icon,
    required this.progress,
    required this.target,
    required this.color,
  });

  final String title;
  final String description;
  final IconData icon;
  final int progress;
  final int target;
  final Color color;

  bool get isUnlocked => progress >= target;
}
