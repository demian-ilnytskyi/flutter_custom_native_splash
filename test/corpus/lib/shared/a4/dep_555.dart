import 'dart:ui';

class DiscoverCategory {
  const DiscoverCategory({
    required this.id,
    required this.title,
    required this.color,
    this.resultType,
    this.metadata,
  });
  final String id;
  final String title;
  final Color color;
  final String? resultType;
  final Map<String, dynamic>? metadata;

  DiscoverCategory copyWith({
    String? id,
    String? title,
    Color? color,
    String? resultType,
    Map<String, dynamic>? metadata,
  }) {
    return DiscoverCategory(
      id: id ?? this.id,
      title: title ?? this.title,
      color: color ?? this.color,
      resultType: resultType ?? this.resultType,
      metadata: metadata ?? this.metadata,
    );
  }
}

class CategoryCourseModel {
  const CategoryCourseModel({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.coursesCount,
  });
  final String id;
  final String title;
  final String imageUrl;
  final int coursesCount;
}
