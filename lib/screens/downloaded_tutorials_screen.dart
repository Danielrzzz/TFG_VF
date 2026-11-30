import 'package:flutter/material.dart';

import '../models/tutorial.dart';
import '../theme/app_colors.dart';
import '../theme/responsive.dart';
import '../widgets/tutorial_card.dart';

/// Pantalla de descargas: tutoriales guardados en JSON en el móvil.
class DownloadedTutorialsScreen extends StatelessWidget {
  const DownloadedTutorialsScreen({
    super.key,
    required this.downloadedTutorials,
    required this.savedIds,
    required this.onToggleSaved,
    required this.onOpenTutorial,
  });

  final List<Tutorial> downloadedTutorials;
  final Set<String> savedIds;
  final ValueChanged<Tutorial> onToggleSaved;
  final void Function(BuildContext, Tutorial) onOpenTutorial;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: constrainReadingWidth(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Descargados',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Aquí puedes ver todos los origamis descargados: ',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        '${downloadedTutorials.length} disponibles sin conexión',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                  ),
                ),
              ),
              if (downloadedTutorials.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyDownloads(),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    0,
                    AppSpacing.md,
                    AppSpacing.lg,
                  ),
                  sliver: SliverLayoutBuilder(
                    builder: (context, constraints) {
                      final columns =
                          catalogGridColumns(constraints.crossAxisExtent);
                      return SliverGrid(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final tutorial = downloadedTutorials[index];
                            return TutorialCard(
                              key: ValueKey('downloaded-${tutorial.id}'),
                              tutorial: tutorial,
                              isSaved: savedIds.contains(tutorial.id),
                              isDownloaded: true,
                              onTap: () => onOpenTutorial(context, tutorial),
                              onToggleSaved: () => onToggleSaved(tutorial),
                            );
                          },
                          childCount: downloadedTutorials.length,
                        ),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          mainAxisSpacing: AppSpacing.sm + 4,
                          crossAxisSpacing: AppSpacing.sm + 4,
                          childAspectRatio: columns == 1 ? 1.05 : 0.82,
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyDownloads extends StatelessWidget {
  const _EmptyDownloads();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.download_for_offline_outlined,
            size: 42,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: AppSpacing.sm + 4),
          Text(
            'Todavía no hay descargas',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Aquí puedes ver todos los origamis descargados: ',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
