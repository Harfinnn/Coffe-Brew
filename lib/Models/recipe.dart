import 'brew_step.dart';

class Recipe {
  final String name;
  final String method;
  final String tips;

  final int coffee;
  final int water;
  final int temperature;
  final int brewDurationSeconds;

  final List<BrewStep> steps;

  const Recipe({
    required this.name,
    required this.method,
    required this.tips,
    required this.coffee,
    required this.water,
    required this.temperature,
    required this.brewDurationSeconds,
    required this.steps,
  });
}