import 'package:flutter/material.dart';

import '../models/tutorial.dart';
import '../theme/app_colors.dart';
import '../theme/responsive.dart';

/// Lista los tutoriales y marca cuáles se han completado en esta sesión.
class LearningPathScreen extends StatelessWidget {
  const LearningPathScreen({
    super.key,
    required this.tutorials,
    required this.completedTutorialIds,
    required this.onOpenTutorial,
  });

  final List<Tutorial> tutorials;
  final Set<String> completedTutorialIds;
  final ValueChanged<Tutorial> onOpenTutorial;

  @override
  Widget build(BuildContext context) {
    final completedCount = tutorials
        .where((tutorial) => completedTutorialIds.contains(tutorial.id))
        .length;
    final progress =
        tutorials.isEmpty ? 0.0 : completedCount / tutorials.length;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Ruta de aprendizaje')),
      body: constrainReadingWidth(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Text(
              'Aprende paso a paso',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Tutoriales completados: $completedCount de ${tutorials.length}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Semantics(
              label: 'Progreso de aprendizaje',
              value: '${(progress * 100).round()} por ciento',
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: colors.surfaceContainerHighest,
                color: colors.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            for (final tutorial in tutorials)
              Card(
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: ListTile(
                  leading: Icon(
                    completedTutorialIds.contains(tutorial.id)
                        ? Icons.check_circle_outline
                        : Icons.radio_button_unchecked,
                    color: colors.primary,
                  ),
                  title: Text(tutorial.title),
                  subtitle: Text(
                    '${tutorial.difficulty} · ${tutorial.duration}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => onOpenTutorial(tutorial),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
