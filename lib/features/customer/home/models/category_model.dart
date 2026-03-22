import 'package:flutter/material.dart';

class CategoryModel {
  final String id;
  final String name;
  final String? nameEn;
  final String? imageUrl;
  final Color? color;

  CategoryModel({
    required this.id,
    required this.name,
    this.nameEn,
    this.imageUrl,
    this.color,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      nameEn: json['nameEn'],
      imageUrl: json['imageUrl'],
      color: json['color'] != null
          ? Color(int.parse(json['color'].replaceFirst('#', '0xFF')))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'nameEn': nameEn,
      'imageUrl': imageUrl,
      'color': color?.value.toRadixString(16),
    };
  }

  // تصنيفات افتراضية
  static List<CategoryModel> defaultCategories() {
    return [
      CategoryModel(id: '1', name: 'فطور', color: Color(0xFFFFB347)),
      CategoryModel(id: '2', name: 'غداء', color: Color(0xFF4CAF50)),
      CategoryModel(id: '3', name: 'عشاء', color: Color(0xFF9C27B0)),
      CategoryModel(id: '4', name: 'حلويات', color: Color(0xFFE91E63)),
      CategoryModel(id: '5', name: 'مشروبات', color: Color(0xFF00BCD4)),
    ];
  }
}
