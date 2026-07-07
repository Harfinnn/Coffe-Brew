import 'package:flutter/material.dart';

import '../models/recipe.dart';
import 'brew_timer_page.dart';

// ─── Theme ───────────────────────────────────────────────
const _bg = Color(0xFF0D0D0D);
const _surface = Color(0xFF1A1A1A);
const _border = Color(0xFF2E2E2E);
const _brown = Color(0xFFC69B6D);
const _textPri = Color(0xFFF0EBE3);
const _textSec = Color(0xFF6B6B6B);

class RecipeDetailPage extends StatelessWidget {
  final Recipe recipe;

  const RecipeDetailPage({super.key, required this.recipe});

  String formatDuration(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remaining = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$remaining';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: _textPri),
        title: const Text(
          'Recipe Detail',
          style: TextStyle(color: _textPri, fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Coffee Icon
              Center(
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    color: _brown.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Icon(
                    getRecipeIcon(recipe.name),
                    size: 70,
                    color: _brown,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              Center(
                child: Column(
                  children: [
                    Text(
                      recipe.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: _textPri,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      recipe.method.toUpperCase(),
                      style: const TextStyle(
                        color: _textSec,
                        fontSize: 14,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _QuickStat(
                      icon: Icons.coffee_rounded,
                      label: "Coffee",
                      value: "${recipe.coffee} g",
                    ),

                    _QuickStat(
                      icon: Icons.water_drop_rounded,
                      label: "Water",
                      value: "${recipe.water} ml",
                    ),

                    _QuickStat(
                      icon: Icons.thermostat_rounded,
                      label: "Temp",
                      value: "${recipe.temperature}°C",
                    ),

                    _QuickStat(
                      icon: Icons.timer_outlined,
                      label: "Time",
                      value: formatDuration(recipe.brewDurationSeconds),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                "Brewing Steps",
                style: TextStyle(
                  color: _textPri,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 16),

              ...List.generate(
                recipe.steps.length,
                (index) => _StepItem(
                  number: index + 1,
                  instruction: recipe.steps[index].instruction,
                  triggerSecond: recipe.steps[index].triggerSecond,
                ),
              ),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.lightbulb_outline, color: _brown),

                        SizedBox(width: 8),

                        Text(
                          "Brewing Tips",
                          style: TextStyle(
                            color: _textPri,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 14),

                    Text(
                      recipe.tips,
                      style: const TextStyle(color: _textSec, height: 1.7),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _brown,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BrewTimerPage(recipe: recipe),
                      ),
                    );
                  },
                  child: const Text(
                    "Start Brewing",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _QuickStat({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border, width: .6),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: _brown.withOpacity(.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 18, color: _brown),
          ),

          const SizedBox(width: 12),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: const TextStyle(color: _textSec, fontSize: 11),
              ),

              const SizedBox(height: 2),

              Text(
                value,
                style: const TextStyle(
                  color: _textPri,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

IconData getRecipeIcon(String name) {
  switch (name.toLowerCase()) {
    case 'v60':
      return Icons.filter_alt_rounded;

    case 'japanese iced coffee':
      return Icons.ac_unit_rounded;

    case 'aeropress':
      return Icons.coffee_rounded;

    case 'kalita wave':
      return Icons.filter_alt_outlined;

    case 'chemex':
      return Icons.local_drink_rounded;

    case 'french press':
      return Icons.coffee_maker_rounded;

    case 'moka pot':
      return Icons.emoji_food_beverage_rounded;

    case 'cold brew':
      return Icons.icecream_rounded;

    default:
      return Icons.coffee_rounded;
  }
}

class _StepItem extends StatelessWidget {
  final int number;
  final int triggerSecond;
  final String instruction;

  const _StepItem({
    required this.number,
    required this.triggerSecond,
    required this.instruction,
  });

  String formatTime(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return "$m:$s";
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: _brown,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                number.toString(),
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  instruction,
                  style: const TextStyle(
                    color: _textPri,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  "Step $number",
                  style: const TextStyle(color: _textSec, fontSize: 12),
                ),
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _brown.withOpacity(.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              formatTime(triggerSecond),
              style: const TextStyle(
                color: _brown,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
