import '../entities/favorite_translation.dart';

/// Defines persistence operations for starred translations.
abstract interface class FavoritesRepository {
  /// Returns every saved favorite, newest first.
  Future<List<FavoriteTranslation>> getAll();
  Future<void> save(FavoriteTranslation favorite);
  Future<void> remove(String id);
}
