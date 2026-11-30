import 'package:flutter/material.dart';

import '../models/tutorial.dart';
import '../theme/app_colors.dart';
import '../theme/responsive.dart';
import '../widgets/fullscreen_image_viewer.dart';
import '../widgets/tutorial_image.dart';

/// Muestra materiales, pasos y acciones de un tutorial concreto.
class TutorialDetailScreen extends StatefulWidget {
  const TutorialDetailScreen({
    super.key,
    required this.tutorial,
    required this.isSaved,
    required this.isCompleted,
    required this.isDownloaded,
    required this.onToggleSaved,
    required this.onDownload,
    required this.onDeleteDownload,
    required this.onComplete,
  });

  final Tutorial tutorial;
  final bool isSaved;
  final bool isCompleted;
  final bool isDownloaded;
  final VoidCallback onToggleSaved;
  final Future<void> Function() onDownload;
  final Future<void> Function() onDeleteDownload;
  final VoidCallback onComplete;

  @override
  State<TutorialDetailScreen> createState() => _TutorialDetailScreenState();
}

class _TutorialDetailScreenState extends State<TutorialDetailScreen> {
  late bool _isSaved;
  late bool _isDownloaded;
  bool _offlineBusy = false;

  @override
  void initState() {
    super.initState();
    _isSaved = widget.isSaved;
    _isDownloaded = widget.isDownloaded;
  }

  @override
  void didUpdateWidget(covariant TutorialDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isDownloaded != widget.isDownloaded) {
      _isDownloaded = widget.isDownloaded;
    }
    if (oldWidget.isSaved != widget.isSaved) {
      _isSaved = widget.isSaved;
    }
  }

  void _toggleSaved() {
    setState(() => _isSaved = !_isSaved);
    widget.onToggleSaved();
  }

  /// Descarga el tutorial o elimina su copia local, según su estado actual.
  Future<void> _toggleOffline() async {
    if (_offlineBusy) return;
    setState(() => _offlineBusy = true);
    try {
      if (_isDownloaded) {
        await widget.onDeleteDownload();
        if (mounted) setState(() => _isDownloaded = false);
      } else {
        await widget.onDownload();
        if (mounted) setState(() => _isDownloaded = true);
      }
    } finally {
      if (mounted) setState(() => _offlineBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            leading: IconButton(
              tooltip: 'Volver',
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            actions: [
              IconButton(
                tooltip: _isSaved ? 'Quitar de guardados' : 'Guardar tutorial',
                onPressed: _toggleSaved,
                icon: Icon(
                  _isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: _isSaved
                      ? Theme.of(context).colorScheme.secondary
                      : Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
          ),
          SliverToBoxAdapter(
            child: constrainReadingWidth(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      button: true,
                      label: 'Ver imagen a pantalla completa',
                      child: GestureDetector(
                        onTap: () => openFullscreenImage(
                          context,
                          child: SizedBox.expand(
                            child: TutorialImage(
                              tutorial: widget.tutorial,
                              iconSize: 120,
                              borderRadius: BorderRadius.zero,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        child: AspectRatio(
                          aspectRatio: 16 / 9,
                          child: TutorialImage(
                            tutorial: widget.tutorial,
                            iconSize: 96,
                            borderRadius: BorderRadius.circular(AppRadii.card),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      widget.tutorial.category.toUpperCase(),
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      widget.tutorial.title,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      widget.tutorial.description,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        Chip(
                          avatar: const Icon(Icons.signal_cellular_alt_rounded,
                              size: 16),
                          label: Text(widget.tutorial.difficulty),
                        ),
                        Chip(
                          avatar: const Icon(Icons.schedule_rounded, size: 16),
                          label: Text(widget.tutorial.duration),
                        ),
                        if (_isDownloaded)
                          Chip(
                            avatar: Icon(
                              Icons.download_done_rounded,
                              size: 16,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            label: const Text('Disponible sin conexión'),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: _isDownloaded
                          ? OutlinedButton.icon(
                              onPressed: _offlineBusy ? null : _toggleOffline,
                              icon: _offlineBusy
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.delete_outline_rounded),
                              label: Text(
                                _offlineBusy
                                    ? 'Eliminando…'
                                    : 'Eliminar descarga',
                              ),
                            )
                          : FilledButton.tonalIcon(
                              onPressed: _offlineBusy ? null : _toggleOffline,
                              icon: _offlineBusy
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.download_rounded),
                              label: Text(
                                _offlineBusy
                                    ? 'Descargando…'
                                    : 'Descargar para usar sin conexión',
                              ),
                            ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Materiales',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ...widget.tutorial.supplies.map(
                      (supply) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle_rounded,
                              color: Theme.of(context).colorScheme.primary,
                              size: 18,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                supply,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Pasos',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        Text(
                          '${widget.tutorial.steps.length} pasos',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ...List.generate(
                      widget.tutorial.steps.length,
                      (index) {
                        final stepImages = widget.tutorial.stepImageUrls;
                        final imageUrl = index < stepImages.length
                            ? stepImages[index]
                            : '';
                        return _StepTile(
                          number: index + 1,
                          text: widget.tutorial.steps[index],
                          imageUrl: imageUrl,
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Card(
                      color: Theme.of(context).colorScheme.tertiaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.lightbulb_outline_rounded,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onTertiaryContainer,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                'Tómate tu tiempo con cada pliegue. '
                                'Un buen pliegue ahora facilita el siguiente.',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onTertiaryContainer,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: FilledButton.icon(
            onPressed: widget.isCompleted ? null : widget.onComplete,
            icon: Icon(
              widget.isCompleted
                  ? Icons.check_circle_rounded
                  : Icons.done_all_rounded,
            ),
            label: Text(
              widget.isCompleted
                  ? 'Tutorial completado'
                  : 'Terminé este origami',
            ),
          ),
        ),
      ),
    );
  }
}

/// Dibuja un paso con su número, texto e imagen opcional.
class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.number,
    required this.text,
    this.imageUrl = '',
  });

  final int number;
  final String text;
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppRadii.control),
                ),
                child: Text(
                  '$number',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm + 4),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(
                    text,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ),
            ],
          ),
          // Foto del paso desde Storage (si hay URL).
          if (imageUrl.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Semantics(
              button: true,
              label: 'Ver imagen del paso $number a pantalla completa',
              child: GestureDetector(
                onTap: () => openFullscreenImage(
                  context,
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Text(
                          'Imagen del paso (pendiente)',
                          style: TextStyle(color: Colors.white70),
                        ),
                      );
                    },
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.control),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return ColoredBox(
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                          child: const Center(
                            child: Text('Imagen del paso (pendiente)'),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
