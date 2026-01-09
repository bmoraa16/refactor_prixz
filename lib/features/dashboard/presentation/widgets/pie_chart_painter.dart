import 'package:flutter/material.dart';
import '../../../categories/domain/entities/category.dart';

class PieChartPainter extends CustomPainter {
  final Map<int, double> data;
  final List<Category> categories;

  PieChartPainter(this.data, this.categories);

  @override
  void paint(Canvas canvas, Size size) {
    final total = data.values.fold<double>(0, (a, b) => a + b);
    if (total <= 0) return;

    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    double startAngle = -3.14159 / 2;

    for (final entry in data.entries) {
      final cat = categories.firstWhere(
        (c) => c.id == entry.key,
        orElse: () => const _Fallback(),
      );

      final sweep = (entry.value / total) * 2 * 3.14159;
      final paint = Paint()
        ..color = Color(cat.color)
        ..style = PaintingStyle.fill;

      canvas.drawArc(rect, startAngle, sweep, true, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _Fallback extends Category {
  const _Fallback()
    : super(id: -1, name: 'N/A', color: 0xFF000000, iconName: 'category');
}
