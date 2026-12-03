import '../entities/favorite_translation.dart';
import '../repositories/favorites_repository.dart';

/// Loads all saved favorites, newest first.
class GetFavorites {
  final FavoritesRepository repository;
  const GetFavorites(this.repository);
  Future<List<FavoriteTranslation>> call() => repository.getAll();
}

/// Saves a translation as a favorite.
class AddFavorite {
  final FavoritesRepository repository;
  const AddFavorite(this.repository);
  Future<void> call(FavoriteTranslation favorite) => repository.save(favorite);
}

/// Removes a favorite by id.
class RemoveFavorite {
  final FavoritesRepository repository;
  const RemoveFavorite(this.repository);
  Future<void> call(String id) => repository.remove(id);
}
