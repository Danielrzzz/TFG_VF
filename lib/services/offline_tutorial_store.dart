import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../models/tutorial.dart';

/// Guarda y lee los tutoriales descargados (JSON en el móvil).
abstract class OfflineTutorialStore {
  Future<Map<String, Tutorial>> loadAll(String uid);

  Future<void> save(String uid, Tutorial tutorial);

  Future<void> remove(String uid, String tutorialId);
}

/// Cada tutorial se guarda como un archivo .json
/// en: documentos/origame_offline/{uid}/{id}.json
/// Si hay imageUrl, también bajamos la foto a {id}.img
class JsonOfflineTutorialStore implements OfflineTutorialStore {
  JsonOfflineTutorialStore({
    Directory? rootDirectory,
    http.Client? httpClient,
  })  : _rootDirectory = rootDirectory,
        _http = httpClient ?? http.Client();

  final Directory? _rootDirectory;
  final http.Client _http;

  Future<Directory> _carpetaUsuario(String uid) async {
    final root = _rootDirectory ?? await getApplicationDocumentsDirectory();
    final dir = Directory('${root.path}/origame_offline/$uid');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  String _nombreSeguro(String tutorialId) {
    return tutorialId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
  }

  Future<File> _archivoJson(String uid, String tutorialId) async {
    final dir = await _carpetaUsuario(uid);
    return File('${dir.path}/${_nombreSeguro(tutorialId)}.json');
  }

  Future<File> _archivoImagen(String uid, String tutorialId) async {
    final dir = await _carpetaUsuario(uid);
    return File('${dir.path}/${_nombreSeguro(tutorialId)}.img');
  }

  @override
  Future<Map<String, Tutorial>> loadAll(String uid) async {
    final dir = await _carpetaUsuario(uid);
    final resultado = <String, Tutorial>{};

    await for (final entity in dir.list()) {
      if (entity is! File || !entity.path.toLowerCase().endsWith('.json')) {
        continue;
      }
      try {
        final texto = await entity.readAsString();
        final decoded = jsonDecode(texto);
        if (decoded is! Map) continue;
        final tutorial = Tutorial.fromJson(
          Map<String, dynamic>.from(decoded),
        );
        resultado[tutorial.id] = tutorial;
      } catch (_) {
        // Si un archivo está mal, lo saltamos.
      }
    }

    return resultado;
  }

  @override
  Future<void> save(String uid, Tutorial tutorial) async {
    // Guardamos la ruta del asset para que offline siga encontrando la foto
    // en el APK (assets/images/tutorials/{id}.png).
    var paraGuardar = tutorial.copyWith(
      imageAsset: tutorial.resolvedImageAsset,
    );

    // Si además hay URL de red, intentamos una copia en disco.
    if (tutorial.hasNetworkImage) {
      try {
        final respuesta = await _http.get(Uri.parse(tutorial.imageUrl));
        if (respuesta.statusCode == 200 && respuesta.bodyBytes.isNotEmpty) {
          final imgFile = await _archivoImagen(uid, tutorial.id);
          await imgFile.writeAsBytes(respuesta.bodyBytes);
          paraGuardar = paraGuardar.copyWith(localImagePath: imgFile.path);
        }
      } catch (_) {
        // Sin copia en disco igual quedan los pasos + imageAsset.
      }
    }

    final file = await _archivoJson(uid, tutorial.id);
    const encoder = JsonEncoder.withIndent('  ');
    await file.writeAsString(encoder.convert(paraGuardar.toJson()));
  }

  @override
  Future<void> remove(String uid, String tutorialId) async {
    final file = await _archivoJson(uid, tutorialId);
    if (await file.exists()) {
      await file.delete();
    }
    final img = await _archivoImagen(uid, tutorialId);
    if (await img.exists()) {
      await img.delete();
    }
  }
}

/// Versión en memoria solo para los tests.
class InMemoryOfflineTutorialStore implements OfflineTutorialStore {
  final Map<String, Map<String, Tutorial>> _porUsuario = {};

  @override
  Future<Map<String, Tutorial>> loadAll(String uid) async {
    return Map<String, Tutorial>.from(_porUsuario[uid] ?? const {});
  }

  @override
  Future<void> save(String uid, Tutorial tutorial) async {
    final carpeta = _porUsuario.putIfAbsent(uid, () => {});
    carpeta[tutorial.id] = tutorial;
  }

  @override
  Future<void> remove(String uid, String tutorialId) async {
    _porUsuario[uid]?.remove(tutorialId);
  }
}
