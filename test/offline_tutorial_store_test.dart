import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:origame/models/tutorial.dart';
import 'package:origame/services/offline_tutorial_store.dart';

void main() {
  late Directory tempRoot;

  setUp(() async {
    tempRoot = await Directory.systemTemp.createTemp('origame_offline_test_');
  });

  tearDown(() async {
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  test('JsonOfflineTutorialStore guarda y carga JSON por usuario', () async {
    final store = JsonOfflineTutorialStore(rootDirectory: tempRoot);
    const tutorial = Tutorial(
      id: 'crane',
      title: 'Grulla de papel',
      category: 'Animales',
      difficulty: 'Intermedio',
      duration: '12 min',
      icon: Icons.flutter_dash,
      color: Color(0xFFDCE9DD),
      description: 'Una figura clásica.',
      supplies: ['1 hoja'],
      steps: ['Paso 1', 'Paso 2'],
      interestIds: ['animals'],
      imageUrl: 'https://example.com/crane.png',
    );

    await store.save('user-a', tutorial);

    final file = File('${tempRoot.path}/origame_offline/user-a/crane.json');
    expect(await file.exists(), isTrue);
    final raw = await file.readAsString();
    expect(raw, contains('"title": "Grulla de papel"'));
    expect(raw, contains('"iconName": "flutter_dash"'));
    expect(raw, contains('"imageUrl"'));
    expect(raw, contains('"imageAsset": "assets/images/tutorials/crane.png"'));
    expect(raw, isNot(contains('iconCodePoint')));

    final loaded = await store.loadAll('user-a');
    expect(loaded.keys, ['crane']);
    expect(loaded['crane']!.title, 'Grulla de papel');
    expect(loaded['crane']!.steps, ['Paso 1', 'Paso 2']);
    expect(loaded['crane']!.icon, Icons.flutter_dash);
    expect(
      loaded['crane']!.resolvedImageAsset,
      'assets/images/tutorials/crane.png',
    );

    expect(await store.loadAll('user-b'), isEmpty);

    await store.remove('user-a', 'crane');
    expect(await file.exists(), isFalse);
    expect(await store.loadAll('user-a'), isEmpty);
  });
}
