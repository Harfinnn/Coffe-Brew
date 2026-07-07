class BrewHistory {
  final String recipeName;
  final int coffee;
  final int water;
  final DateTime brewedAt;

  final int rating;
  final String notes;

  BrewHistory({
    required this.recipeName,
    required this.coffee,
    required this.water,
    required this.brewedAt,
    required this.rating,
    required this.notes,
  });
}
