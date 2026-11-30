import 'package:flutter/material.dart';

import '../models/tutorial.dart';
import '../theme/app_colors.dart';
import 'tutorial_image.dart';

/// Tarjeta reutilizable del catálogo con imagen, datos y favorito.
class TutorialCard extends StatelessWidget {
  const TutorialCard({
    super.key,
    required this.tutorial,
    required this.isSaved,
    required this.isDownloaded,
    required this.onTap,
    required this.onToggleSaved,
  });

  final Tutorial tutorial;
  final bool isSaved;
  final bool isDownloaded;
  final VoidCallback onTap;
  final VoidCallback onToggleSaved;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label:
          '${tutorial.title}. ${tutorial.difficulty}. ${tutorial.duration}'
          '${isDownloaded ? '. Disponible sin conexión' : ''}',
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.card),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm + 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: TutorialImage(tutorial: tutorial),
                      ),
                      Align(
                        alignment: Alignment.topRight,
                        child: IconButton(
                          onPressed: onToggleSaved,
                          tooltip: isSaved
                              ? 'Quitar de guardados'
                              : 'Guardar tutorial',
                          icon: Icon(
                            isSaved
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            color: isSaved
                                ? Theme.of(context).colorScheme.secondary
                                : Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ),
                      if (isDownloaded)
                        Align(
                          alignment: Alignment.topLeft,
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            child: Icon(
                              Icons.download_done_rounded,
                              size: 20,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm + 2),
                Text(
                  tutorial.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${tutorial.difficulty} · ${tutorial.duration}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
