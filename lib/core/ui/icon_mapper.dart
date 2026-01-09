import 'package:flutter/material.dart';

IconData iconFromName(String name) {
  switch (name) {
    case 'restaurant':
      return Icons.restaurant;
    case 'directions_car':
      return Icons.directions_car;
    case 'movie':
      return Icons.movie;
    case 'shopping_cart':
      return Icons.shopping_cart;
    case 'home':
      return Icons.home;
    case 'fitness_center':
      return Icons.fitness_center;
    case 'local_hospital':
      return Icons.local_hospital;
    case 'school':
      return Icons.school;
    case 'work':
      return Icons.work;
    case 'category':
    default:
      return Icons.category;
  }
}
