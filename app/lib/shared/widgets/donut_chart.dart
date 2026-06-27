import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/theme/category_palette.dart';
import '../../core/theme/tokens.dart';
import '../../data/models/dashboard.dart';
import 'amount_text.dart';

/// Donut of spend-by-category (fl_chart), with the month total in the center.
class DonutChart extends StatelessWidget {
  final List<CategorySlice> data;
  final double size;
  final double thickness;
  final String centerLabel;

  const DonutChart({
    super.key,
    required this.data,
    this.size = 150,
    this.thickness = 24,
    this.centerLabel = 'Spent',
  });

  @override
  Widget build(BuildContext context) {
    final total = data.fold<double>(0, (s, d) => s + d.value);
    final sections = data.isEmpty
        ? [
            PieChartSectionData(
                value: 1, color: AppColors.slate100, radius: thickness, showTitle: false),
          ]
        : data
            .map((d) => PieChartSectionData(
                  value: d.value <= 0 ? 0.0001 : d.value,
                  color: CategoryStyle.color(d.colorToken),
                  radius: thickness,
                  showTitle: false,
                ))
            .toList();

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sections: sections,
              sectionsSpace: data.length > 1 ? 2 : 0,
              centerSpaceRadius: (size - thickness * 2) / 2,
              startDegreeOffset: -90,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(centerLabel,
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted)),
              const SizedBox(height: 2),
              AmountText(total, size: 22, weight: FontWeight.w700),
            ],
          ),
        ],
      ),
    );
  }
}
