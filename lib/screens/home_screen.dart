import 'package:flutter/material.dart';

import '../models/tutorial.dart';
import '../theme/app_colors.dart';
import '../theme/responsive.dart';
import '../widgets/tutorial_card.dart';

/// Catálogo principal: búsqueda, filtros, gustos y tutoriales guardados.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.username,
    required this.isSavedTab,
    required this.initialInterestIds,
    required this.onEditInterests,
    required this.onOpenProfile,
    required this.onOpenLearningPath,
    required this.onLogout,
    required this.tutorials,
    required this.savedIds,
    required this.downloadedIds,
    required this.onToggleSaved,
    required this.onOpenTutorial,
  });

  final String username;
  final bool isSavedTab;
  final List<String> initialInterestIds;
  final Future<List<String>?> Function(List<String> interestIds)
      onEditInterests;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenLearningPath;
  final Future<void> Function() onLogout;
  final List<Tutorial> tutorials;
  final Set<String> savedIds;
  final Set<String> downloadedIds;
  final ValueChanged<Tutorial> onToggleSaved;
  final void Function(BuildContext, Tutorial) onOpenTutorial;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Filtros rápidos por categoría / dificultad.
  static const _filters = <({String id, String label})>[
    (id: 'All', label: 'Todos'),
    (id: 'Animales', label: 'Animales'),
    (id: 'Dinosaurios', label: 'Dinosaurios'),
    (id: 'Flores', label: 'Flores'),
    (id: 'Principiante', label: 'Principiante'),
  ];

  final _searchController = TextEditingController();
  late Set<String> _selectedInterests = widget.initialInterestIds.toSet();
  String _selectedFilter = 'All';
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Aplica todos los filtros a la lista recibida desde Firestore.
  List<Tutorial> get _visibleTutorials {
    return widget.tutorials.where((tutorial) {
      final matchesInterest = widget.isSavedTab ||
          _selectedInterests.isEmpty ||
          tutorial.interestIds.any(_selectedInterests.contains);
      final matchesSaved =
          !widget.isSavedTab || widget.savedIds.contains(tutorial.id);
      final matchesFilter = switch (_selectedFilter) {
        'Animales' => tutorial.category == 'Animales',
        'Dinosaurios' => tutorial.category == 'Dinosaurios',
        'Flores' => tutorial.category == 'Flores',
        'Principiante' => tutorial.difficulty == 'Principiante',
        _ => true,
      };
      final query = _searchQuery.trim().toLowerCase();
      final matchesSearch = query.isEmpty ||
          tutorial.title.toLowerCase().contains(query) ||
          tutorial.category.toLowerCase().contains(query);
      return matchesInterest && matchesSaved && matchesFilter && matchesSearch;
    }).toList();
  }

  Future<void> _editInterests() async {
    final selected = await widget.onEditInterests(_selectedInterests.toList());
    if (!mounted || selected == null) return;
    setState(() => _selectedInterests = selected.toSet());
  }

  @override
  Widget build(BuildContext context) {
    final isSavedTab = widget.isSavedTab;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: constrainReadingWidth(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = catalogGridColumns(constraints.maxWidth);
              return CustomScrollView(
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
                          Row(
                            children: [
                              ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(AppRadii.control),
                                child: Image.asset(
                                  'assets/images/Logo.png',
                                  width: 40,
                                  height: 40,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Text(
                                'OriGame',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                    ),
                              ),
                              const Spacer(),
                              Flexible(
                                child: Text(
                                  widget.username,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.labelLarge,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Perfil',
                                onPressed: widget.onOpenProfile,
                                icon: const Icon(Icons.account_circle_outlined),
                              ),
                              IconButton(
                                tooltip: 'Cerrar sesión',
                                onPressed: widget.onLogout,
                                icon: const Icon(Icons.logout_rounded),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            isSavedTab
                                ? 'Tus tutoriales guardados'
                                : 'Aprende origami paso a paso',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            isSavedTab
                                ? 'Los pliegues que quieres repetir más adelante.'
                                : 'Elige un tutorial, sigue los pasos y practica '
                                    'a tu ritmo.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          OutlinedButton.icon(
                            onPressed: _editInterests,
                            icon: const Icon(Icons.tune_rounded),
                            label: Text(
                              _selectedInterests.isEmpty
                                  ? 'Mis gustos'
                                  : 'Mis gustos (${_selectedInterests.length})',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextField(
                            controller: _searchController,
                            onChanged: (value) =>
                                setState(() => _searchQuery = value),
                            textInputAction: TextInputAction.search,
                            decoration: InputDecoration(
                              hintText: 'Buscar figuras, animales, flores…',
                              prefixIcon: Icon(
                                Icons.search_rounded,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              suffixIcon:
                                  ValueListenableBuilder<TextEditingValue>(
                                valueListenable: _searchController,
                                builder: (context, value, _) => value
                                        .text.isEmpty
                                    ? const SizedBox.shrink()
                                    : IconButton(
                                        tooltip: 'Borrar búsqueda',
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() => _searchQuery = '');
                                        },
                                        icon: const Icon(Icons.close_rounded),
                                      ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Card(
                            child: ListTile(
                              leading: Icon(
                                Icons.route_rounded,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              title: const Text('Ruta de aprendizaje'),
                              subtitle: const Text(
                                'Un pliegue cada vez, a tu ritmo.',
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: widget.onOpenLearningPath,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  isSavedTab
                                      ? 'Colección guardada'
                                      : 'Tutoriales',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ),
                              Text(
                                '${_visibleTutorials.length} disponibles',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: [
                              for (final filter in _filters)
                                ChoiceChip(
                                  label: Text(filter.label),
                                  selected: filter.id == _selectedFilter,
                                  onSelected: (_) => setState(
                                    () => _selectedFilter = filter.id,
                                  ),
                                  showCheckmark: false,
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                      ),
                    ),
                  ),
                  if (_visibleTutorials.isEmpty)
                    SliverToBoxAdapter(
                      child: _EmptyState(
                        isSavedTab: isSavedTab,
                        hasInterestFilter: _selectedInterests.isNotEmpty,
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        0,
                        AppSpacing.md,
                        AppSpacing.lg,
                      ),
                      sliver: SliverGrid(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final tutorial = _visibleTutorials[index];
                            return TutorialCard(
                              key: ValueKey(tutorial.id),
                              tutorial: tutorial,
                              isSaved: widget.savedIds.contains(tutorial.id),
                              isDownloaded:
                                  widget.downloadedIds.contains(tutorial.id),
                              onTap: () =>
                                  widget.onOpenTutorial(context, tutorial),
                              onToggleSaved: () =>
                                  widget.onToggleSaved(tutorial),
                            );
                          },
                          childCount: _visibleTutorials.length,
                        ),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          mainAxisSpacing: AppSpacing.sm + 4,
                          crossAxisSpacing: AppSpacing.sm + 4,
                          childAspectRatio: columns == 1 ? 1.05 : 0.82,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Mensaje mostrado cuando ningún tutorial cumple los filtros.
class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.isSavedTab,
    required this.hasInterestFilter,
  });

  final bool isSavedTab;
  final bool hasInterestFilter;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bookmark_border_rounded,
            size: 42,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: AppSpacing.sm + 4),
          Text(
            isSavedTab
                ? 'Todavía no has guardado nada.'
                : hasInterestFilter
                    ? 'Aún no hay origamis de estos gustos.'
                    : 'No hay resultados.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            isSavedTab
                ? 'Pulsa el marcador de un tutorial para guardarlo aquí.'
                : hasInterestFilter
                    ? 'Prueba otros gustos o vuelve a Mis gustos para ver '
                        'todo el catálogo.'
                    : 'Prueba otra búsqueda o cambia el filtro.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
