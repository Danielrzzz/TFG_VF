import 'package:flutter/material.dart';

// Iconos del catálogo. En Firestore/JSON guardamos el nombre.
const Map<String, IconData> tutorialIconsByName = {
  'flutter_dash': Icons.flutter_dash,
  'pets_rounded': Icons.pets_rounded,
  'local_florist_rounded': Icons.local_florist_rounded,
  'sailing_rounded': Icons.sailing_rounded,
  'cruelty_free_rounded': Icons.cruelty_free_rounded,
  'account_balance_rounded': Icons.account_balance_rounded,
  'toys_rounded': Icons.toys_rounded,
  'videogame_asset_rounded': Icons.videogame_asset_rounded,
  'sports_soccer_rounded': Icons.sports_soccer_rounded,
  'flight_rounded': Icons.flight_rounded,
  'star_rounded': Icons.star_rounded,
  'home_rounded': Icons.home_rounded,
  'favorite_rounded': Icons.favorite_rounded,
  'sports_basketball_rounded': Icons.sports_basketball_rounded,
};

/// Convierte un icono Material en el nombre que se guarda en JSON/Firestore.
String tutorialIconName(IconData icon) {
  for (final entry in tutorialIconsByName.entries) {
    if (entry.value.codePoint == icon.codePoint &&
        entry.value.fontFamily == icon.fontFamily) {
      return entry.key;
    }
  }
  return 'flutter_dash';
}

/// Recupera el icono por su nombre o usa uno seguro si no existe.
IconData tutorialIconFromName(String? name) {
  if (name == null || name.isEmpty) {
    return Icons.flutter_dash;
  }
  return tutorialIconsByName[name] ?? Icons.flutter_dash;
}

/// Datos completos de una figura y sus instrucciones de origami.
class Tutorial {
  const Tutorial({
    required this.id,
    required this.title,
    required this.category,
    required this.difficulty,
    required this.duration,
    required this.icon,
    required this.color,
    required this.description,
    required this.supplies,
    required this.steps,
    this.interestIds = const [],
    // Asset en el APK, ej. assets/images/tutorials/crane.png
    this.imageAsset = '',
    // URL opcional (legacy / Storage). Se usa solo si no hay asset.
    this.imageUrl = '',
    // Ruta tipo tutorials/crane.png → se convierte a asset local.
    this.storagePath = '',
    // URLs de fotos por paso (mismo orden que [steps]).
    this.stepImageUrls = const [],
    // Tras descargar offline: copia bajada a disco (si había URL).
    this.localImagePath = '',
  });

  final String id;
  final String title;
  final String category;
  final String difficulty;
  final String duration;
  final IconData icon;
  final Color color;
  final String description;
  final List<String> supplies;
  final List<String> steps;
  final List<String> interestIds;
  final String imageAsset;
  final String imageUrl;
  final String storagePath;
  final List<String> stepImageUrls;
  final String localImagePath;

  bool get hasNetworkImage => imageUrl.trim().isNotEmpty;
  bool get hasLocalImage => localImagePath.trim().isNotEmpty;

  /// Ruta del PNG/JPG dentro de assets (prioridad: imageAsset → storagePath → id).
  String get resolvedImageAsset {
    final explicit = imageAsset.trim();
    if (explicit.isNotEmpty) {
      if (explicit.startsWith('assets/')) return explicit;
      return 'assets/images/tutorials/$explicit';
    }

    final storage = storagePath.trim();
    if (storage.isNotEmpty) {
      final name = storage.split('/').last;
      if (name.isNotEmpty) {
        return 'assets/images/tutorials/$name';
      }
    }

    final safeId = id.trim();
    if (safeId.isEmpty) return '';
    return 'assets/images/tutorials/$safeId.png';
  }

  bool get hasBundledImage => resolvedImageAsset.isNotEmpty;

  Tutorial copyWith({
    String? localImagePath,
    String? imageUrl,
    String? imageAsset,
  }) {
    return Tutorial(
      id: id,
      title: title,
      category: category,
      difficulty: difficulty,
      duration: duration,
      icon: icon,
      color: color,
      description: description,
      supplies: supplies,
      steps: steps,
      interestIds: interestIds,
      imageAsset: imageAsset ?? this.imageAsset,
      imageUrl: imageUrl ?? this.imageUrl,
      storagePath: storagePath,
      stepImageUrls: stepImageUrls,
      localImagePath: localImagePath ?? this.localImagePath,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'difficulty': difficulty,
      'duration': duration,
      'iconName': tutorialIconName(icon),
      'color': color.toARGB32(),
      'description': description,
      'supplies': supplies,
      'steps': steps,
      'interestIds': interestIds,
      'imageAsset': imageAsset.isNotEmpty ? imageAsset : resolvedImageAsset,
      'imageUrl': imageUrl,
      'storagePath': storagePath,
      'stepImageUrls': stepImageUrls,
      'localImagePath': localImagePath,
    };
  }

  /// Documento de Firestore (sin campos solo-locales).
  Map<String, dynamic> toFirestoreMap() {
    return {
      'title': title,
      'category': category,
      'difficulty': difficulty,
      'duration': duration,
      'iconName': tutorialIconName(icon),
      'color': color.toARGB32(),
      'description': description,
      'supplies': supplies,
      'steps': steps,
      'interestIds': interestIds,
      'imageUrl': imageUrl,
      'storagePath': storagePath,
      'stepImageUrls': stepImageUrls,
    };
  }

  factory Tutorial.fromJson(Map<String, dynamic> json) {
    final iconName = json['iconName'] as String?;
    final icon = tutorialIconFromName(iconName);

    final colorValue = json['color'];
    final color = colorValue is int
        ? Color(colorValue)
        : Color(int.parse(colorValue.toString()));

    return Tutorial(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      category: json['category'] as String? ?? '',
      difficulty: json['difficulty'] as String? ?? '',
      duration: json['duration'] as String? ?? '',
      icon: icon,
      color: color,
      description: json['description'] as String? ?? '',
      supplies: (json['supplies'] as List<dynamic>?)?.cast<String>() ?? const [],
      steps: (json['steps'] as List<dynamic>?)?.cast<String>() ?? const [],
      interestIds:
          (json['interestIds'] as List<dynamic>?)?.cast<String>() ?? const [],
      imageAsset: (json['imageAsset'] as String?) ?? '',
      imageUrl: (json['imageUrl'] as String?) ?? '',
      storagePath: (json['storagePath'] as String?) ?? '',
      stepImageUrls:
          (json['stepImageUrls'] as List<dynamic>?)?.cast<String>() ??
              (json['stepImageAssets'] as List<dynamic>?)?.cast<String>() ??
              const [],
      localImagePath: (json['localImagePath'] as String?) ?? '',
    );
  }

  factory Tutorial.fromFirestore(String id, Map<String, dynamic> data) {
    return Tutorial.fromJson({...data, 'id': id});
  }
}
