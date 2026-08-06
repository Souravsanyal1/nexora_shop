import 'package:flutter/material.dart';

class CategoryModel {
  final String id;
  final String name;
  final String imageUrl;
  final IconData icon;
  final List<String> subCategories;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.icon,
    this.subCategories = const [],
  });
}
