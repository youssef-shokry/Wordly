import '../../domain/entities/favorite_translation.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../datasources/hive_favorites_datasource.dart';

/// Connects the favorites repository contract to the Hive data source.
class FavoritesRepositoryImpl implements FavoritesRepository {
  final HiveFavoritesDataSource dataSource;
  const FavoritesRepositoryImpl(this.dataSource);

  @override
  Future<List<FavoriteTranslation>> getAll() async => dataSource.getAll();

  @override
  Future<void> save(FavoriteTranslation favorite) =>
      dataSource.save(favorite);

  @override
  Future<void> remove(String id) => dataSource.remove(id);
}
