import '../../domain/entities/favorite_translation.dart';
import '../../domain/entities/translation_language.dart';

/// Holds the saved favorites and the current search query.
class FavoritesState {
  final List<FavoriteTranslation> items;
  final String query;
  final bool isLoading;
  final String? errorMessage;

  const FavoritesState({
    this.items = const [],
    this.query = '',
    this.isLoading = true,
    this.errorMessage,
  });

  /// Favorites matching the query in either text or either language name.
  List<FavoriteTranslation> get visibleItems {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items.where((item) {
      final source = TranslationLanguage.fromCode(item.sourceCode);
      final target = TranslationLanguage.fromCode(item.targetCode);
      return item.sourceText.toLowerCase().contains(q) ||
          item.translatedText.toLowerCase().contains(q) ||
          (source?.name.toLowerCase().contains(q) ?? false) ||
          (target?.name.toLowerCase().contains(q) ?? false) ||
          (target?.nativeName?.contains(q) ?? false);
    }).toList(growable: false);
  }

  bool contains(String id) => items.any((item) => item.id == id);

  FavoritesState copyWith({
    List<FavoriteTranslation>? items,
    String? query,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) => FavoritesState(
    items: items ?? this.items,
    query: query ?? this.query,
    isLoading: isLoading ?? this.isLoading,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}
