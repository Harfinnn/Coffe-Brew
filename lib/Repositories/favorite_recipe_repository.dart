class FavoriteRecipeRepository {
  static final List<String> _favorites = [];

  static List<String> getAll() {
    return _favorites;
  }

  static bool isFavorite(String recipeName) {
    return _favorites.contains(recipeName);
  }

  static void toggle(String recipeName) {
    if (_favorites.contains(recipeName)) {
      _favorites.remove(recipeName);
    } else {
      _favorites.add(recipeName);
    }
  }
}
