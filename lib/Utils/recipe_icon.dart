import 'package:flutter/material.dart';

IconData getRecipeIcon(String name) {
  switch (name.toLowerCase()) {
    case 'v60':
      return Icons.filter_alt_rounded;

    case 'aeropress':
      return Icons.coffee_rounded;

    case 'espresso':
      return Icons.local_cafe_rounded;

    case 'french press':
      return Icons.coffee_maker_rounded;

    case 'chemex':
      return Icons.filter_vintage_rounded;

    case 'moka pot':
      return Icons.emoji_food_beverage_rounded;

    default:
      return Icons.coffee_rounded;
  }
}
