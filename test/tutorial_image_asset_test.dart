import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:origame/models/tutorial.dart';

Tutorial _base({
  String id = 'crane',
  String imageAsset = '',
  String storagePath = '',
}) {
  return Tutorial(
    id: id,
    title: 'Test',
    category: 'Animales',
    difficulty: 'Fácil',
    duration: '5 min',
    icon: Icons.flutter_dash,
    color: const Color(0xFFDCE9DD),
    description: 'desc',
    supplies: const [],
    steps: const ['uno'],
    imageAsset: imageAsset,
    storagePath: storagePath,
  );
}

void main() {
  test('resolvedImageAsset usa id por defecto', () {
    expect(
      _base().resolvedImageAsset,
      'assets/images/tutorials/crane.png',
    );
  });

  test('resolvedImageAsset respeta imageAsset explícito', () {
    expect(
      _base(imageAsset: 'assets/images/tutorials/frog.png').resolvedImageAsset,
      'assets/images/tutorials/frog.png',
    );
    expect(
      _base(imageAsset: 'boat.png').resolvedImageAsset,
      'assets/images/tutorials/boat.png',
    );
  });

  test('resolvedImageAsset usa basename de storagePath', () {
    expect(
      _base(storagePath: 'tutorials/dino_trex.png').resolvedImageAsset,
      'assets/images/tutorials/dino_trex.png',
    );
  });
}
