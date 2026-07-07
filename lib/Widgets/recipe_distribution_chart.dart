import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

const _surface = Color(0xFF1A1A1A);
const _border = Color(0xFF2E2E2E);
const _brown = Color(0xFFC69B6D);
const _textPri = Color(0xFFF0EBE3);
const _textSec = Color(0xFF6B6B6B);

class RecipeDistributionChart extends StatelessWidget {
  final Map<String, int> recipeCount;

  const RecipeDistributionChart({super.key, required this.recipeCount});

  @override
  Widget build(BuildContext context) {
    if (recipeCount.isEmpty) {
      return const SizedBox();
    }

    final colors = [
      _brown,
      Colors.orange,
      Colors.blueGrey,
      Colors.teal,
      Colors.deepOrange,
      Colors.amber,
      Colors.indigo,
      Colors.green,
    ];

    final total = recipeCount.values.fold<int>(0, (a, b) => a + b);

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _border, width: .6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Recipe Distribution",
            style: TextStyle(
              color: _textPri,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 4),

          const Text(
            "Your most brewed recipes",
            style: TextStyle(color: _textSec),
          ),

          const Divider(color: _border, height: 32),

          SizedBox(
            height: 250,
            child: PieChart(
              PieChartData(
                centerSpaceRadius: 60,
                sectionsSpace: 3,
                pieTouchData: PieTouchData(enabled: true),
                sections: recipeCount.entries.toList().asMap().entries.map((e) {
                  final index = e.key;
                  final item = e.value;

                  final percentage = (item.value / total * 100).toStringAsFixed(
                    0,
                  );

                  return PieChartSectionData(
                    color: colors[index % colors.length],
                    value: item.value.toDouble(),
                    title: "$percentage%",
                    radius: 78,
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          const SizedBox(height: 24),

          ...recipeCount.entries.toList().asMap().entries.map((e) {
            final index = e.key;
            final item = e.value;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: colors[index % colors.length],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Text(
                      item.key,
                      style: const TextStyle(
                        color: _textPri,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  Text(
                    "${item.value} brews",
                    style: const TextStyle(color: _textSec),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
