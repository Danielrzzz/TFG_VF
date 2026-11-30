/// Opciones de metas que se muestran al crear la cuenta.
class GoalOption {
  const GoalOption({
    required this.id,
    required this.title,
    required this.description,
  });

  final String id;
  final String title;
  final String description;
}

/// Las 4 metas del onboarding. Se pueden cambiar título y descripción.
const List<GoalOption> goalOptions = [
  GoalOption(
    id: 'MejoraCognitiva',
    title: 'Mejora Cognitiva',
    description:
        'Aumenta la dificultad según vayas recordando viejos origamis, se trabaja con origamis compuestos.',
  ),
  GoalOption(
    id: 'NuevoPasatiempo',
    title: 'Nuevo en Origami',
    description:
        'va aumentando la dificultad según vas completando Origamis, la mejor opción si estás comenzando.',
  ),
  GoalOption(
    id: 'Juegos',
    title: 'Juegos con familia o amigos',
    description:
        'Origamis con retos de tiempo, se pueden agregar participantes a los Origamis para realizarlos en conjunto.',
  ),
  GoalOption(
    id: 'MaestroOrigami',
    title: 'Ya se de Origami',
    description:
        'Ya conoces de Origamis y quieres comenzar por retos más difíciles. Diseñado para poner a prueba a los más experimentados.',
  ),
];
