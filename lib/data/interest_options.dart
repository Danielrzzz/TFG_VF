import 'package:flutter/material.dart';

/// Opción de gusto que se muestra con un nombre y un icono.
class InterestOption {
  const InterestOption({
    required this.id,
    required this.title,
    required this.icon,
  });

  final String id;
  final String title;
  final IconData icon;
}

const interestOptions = <InterestOption>[
  InterestOption(
    id: 'dinosaurs',
    title: 'Dinosaurios',
    icon: Icons.cruelty_free_rounded,
  ),
  InterestOption(
    id: 'animals',
    title: 'Animales',
    icon: Icons.pets_rounded,
  ),
  InterestOption(
    id: 'objects',
    title: 'Objetos',
    icon: Icons.toys_rounded,
  ),
  InterestOption(
    id: 'flowers',
    title: 'Flores',
    icon: Icons.local_florist_rounded,
  ),
  InterestOption(
    id: 'airplanes',
    title: 'Aviones',
    icon: Icons.flight_rounded,
  ),
];
