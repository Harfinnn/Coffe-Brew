import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

const _surface = Color(0xFF1A1A1A);
const _border = Color(0xFF2E2E2E);
const _brown = Color(0xFFC69B6D);
const _textPri = Color(0xFFF0EBE3);
const _textSec = Color(0xFF6B6B6B);

class WeeklyBrewChart extends StatelessWidget {
  final List<int> weeklyData;

  const WeeklyBrewChart({super.key, required this.weeklyData});

  @override
  Widget build(BuildContext context) {
    final maxValue = weeklyData.every((e) => e == 0)
        ? 5.0
        : (weeklyData.reduce((a, b) => a > b ? a : b) + 2).toDouble();

    const days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];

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
            "Weekly Activity",
            style: TextStyle(
              color: _textPri,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 4),

          const Text(
            "Your brewing frequency this week",
            style: TextStyle(color: _textSec),
          ),

          const Divider(color: _border, height: 32),

          SizedBox(
            height: 260,
            child: BarChart(
              BarChartData(
                maxY: maxValue,

                alignment: BarChartAlignment.spaceAround,

                gridData: const FlGridData(show: false),

                borderData: FlBorderData(show: false),

                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem(
                        "${days[group.x]}\n${weeklyData[group.x]} brews",
                        const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                ),

                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),

                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),

                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),

                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() < 0 || value.toInt() > 6) {
                          return const SizedBox();
                        }

                        return Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(
                            days[value.toInt()],
                            style: const TextStyle(
                              color: _textSec,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                barGroups: List.generate(weeklyData.length, (index) {
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: weeklyData[index].toDouble(),
                        width: 20,
                        color: _brown,
                        borderRadius: BorderRadius.circular(30),

                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: maxValue,
                          color: _border,
                        ),
                      ),
                    ],
                  );
                }),
              ),

              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
            ),
          ),
        ],
      ),
    );
  }
}
