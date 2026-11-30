import 'package:flutter/widgets.dart';

/// Anchos para adaptar la UI a móvil y tablet.
class AppBreakpoints {
  static const phoneNarrow = 400.0;
  static const tablet = 700.0;
  static const contentMax = 760.0;
}

/// Número de columnas del catálogo según el ancho.
int catalogGridColumns(double width) {
  if (width < AppBreakpoints.phoneNarrow) return 1;
  if (width < AppBreakpoints.tablet) return 2;
  return 3;
}

/// En tablets limitamos el ancho de lectura.
Widget constrainReadingWidth({required Widget child}) {
  return Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppBreakpoints.contentMax),
      child: child,
    ),
  );
}
