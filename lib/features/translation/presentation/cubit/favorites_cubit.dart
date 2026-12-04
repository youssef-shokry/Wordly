import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/favorite_translation.dart';
import '../../domain/usecases/favorites_use_cases.dart';
import '../state/favorites_state.dart';

/// Owns the list of starred translations and the favorites search query.
class FavoritesCubit extends Cubit<FavoritesState> {
  final GetFavorites getFavorites;
  final AddFavorite addFavorite;
  final RemoveFavorite removeFavorite;

  FavoritesCubit({
    required this.getFavorites,
    required this.addFavorite,
    required this.removeFavorite,
  }) : super(const FavoritesState());

  /// Loads saved favorites from storage.
  Future<void> load() async {
    try {
      final items = await getFavorites();
      if (isClosed) return;
      emit(state.copyWith(items: items, isLoading: false, clearError: true));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Could not load your favorites.',
        ),
      );
    }
  }

  /// Called when the signed-in account changes: drops the previous account's
  /// favorites from memory right away, then loads the new account's own.
  Future<void> reloadForAccount() async {
    emit(const FavoritesState());
    await load();
  }

  /// Updates the search text used to filter the list.
  void search(String query) => emit(state.copyWith(query: query));

  /// Whether this exact translation is currently starred.
  bool isFavorite({
    required String sourceCode,
    required String targetCode,
    required String sourceText,
  }) => state.contains(
    FavoriteTranslation.buildId(
      sourceCode: sourceCode,
      targetCode: targetCode,
      sourceText: sourceText,
    ),
  );

  /// Stars the translation, or un-stars it when it is already saved.
  Future<void> toggle({
    required String sourceCode,
    required String targetCode,
    required String sourceText,
    required String translatedText,
  }) async {
    final id = FavoriteTranslation.buildId(
      sourceCode: sourceCode,
      targetCode: targetCode,
      sourceText: sourceText,
    );
    if (state.contains(id)) {
      await remove(id);
    } else {
      await add(
        FavoriteTranslation.create(
          sourceCode: sourceCode,
          targetCode: targetCode,
          sourceText: sourceText,
          translatedText: translatedText,
        ),
      );
    }
  }

  /// Saves a favorite and shows it at the top of the list.
  Future<void> add(FavoriteTranslation favorite) async {
    final previous = state.items;
    final updated = [
      favorite,
      ...previous.where((item) => item.id != favorite.id),
    ];
    emit(state.copyWith(items: updated, clearError: true));
    try {
      await addFavorite(favorite);
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          items: previous,
          errorMessage: 'Could not save this translation.',
        ),
      );
    }
  }

  /// Removes a favorite from the list and from storage.
  Future<void> remove(String id) async {
    final previous = state.items;
    emit(
      state.copyWith(
        items: previous.where((item) => item.id != id).toList(growable: false),
        clearError: true,
      ),
    );
    try {
      await removeFavorite(id);
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          items: previous,
          errorMessage: 'Could not remove this favorite.',
        ),
      );
    }
  }
}
