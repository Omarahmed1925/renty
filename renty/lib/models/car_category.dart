import 'package:flutter/material.dart';

class CarCategory {
  final String name;
  final String displayName;
  final IconData icon;
  final List<String> cars;

  const CarCategory({
    required this.name,
    required this.displayName,
    required this.icon,
    required this.cars,
  });
}
