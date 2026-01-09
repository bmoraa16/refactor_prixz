import 'package:equatable/equatable.dart';

class Category extends Equatable {
  final int id; // 0 = nuevo
  final String name;
  final int color;
  final String iconName;

  const Category({
    required this.id,
    required this.name,
    required this.color,
    required this.iconName,
  });

  Category copyWith({int? id, String? name, int? color, String? iconName}) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      iconName: iconName ?? this.iconName,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'nombre': name,
    'color': color,
    'icono': iconName,
  };

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    id: (json['id'] as num).toInt(),
    name: json['nombre'] as String,
    color: (json['color'] as num).toInt(),
    iconName: json['icono'] as String,
  );

  @override
  List<Object?> get props => [id, name, color, iconName];
}
