import 'package:hive_ce/hive.dart';

import '../../domain/entities/favorite_translation.dart';

/// Reads and writes starred translations in a Hive box.
///
/// Every entry belongs to one account: it is stored under the key
/// `<uid>:<favoriteId>` together with a `uid` field, so favorites of
/// different accounts never mix, even on the same device.
class HiveFavoritesDataSource {
  final Box<dynamic> favoritesBox;

  /// Returns the uid of the currently signed-in account (null if signed out).
  final String? Function() currentUid;
  const HiveFavoritesDataSource(this.favoritesBox, {required this.currentUid});

  String _key(String uid, String id) => '$uid:$id';

  /// Loads the current account's favorites newest first, skipping entries
  /// that are malformed or that belong to another account.
  List<FavoriteTranslation> getAll() {
    final uid = currentUid();
    if (uid == null) return const [];
    final items = <FavoriteTranslation>[];
    for (final raw in favoritesBox.values) {
      if (raw is! Map || raw['uid'] != uid) continue;
      final item = _fromMap(raw);
      if (item != null) items.add(item);
    }
    items.sort((a, b) => b.savedAt.compareTo(a.savedAt));
    return items;
  }

  Future<void> save(FavoriteTranslation favorite) async {
    final uid = currentUid();
    if (uid == null) return;
    await favoritesBox.put(_key(uid, favorite.id), {
      'uid': uid,
      'id': favorite.id,
      'sourceCode': favorite.sourceCode,
      'targetCode': favorite.targetCode,
      'sourceText': favorite.sourceText,
      'translatedText': favorite.translatedText,
      'savedAt': favorite.savedAt.millisecondsSinceEpoch,
    });
  }

  Future<void> remove(String id) async {
    final uid = currentUid();
    if (uid == null) return;
    await favoritesBox.delete(_key(uid, id));
  }

  FavoriteTranslation? _fromMap(dynamic raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final sourceCode = raw['sourceCode'];
    final targetCode = raw['targetCode'];
    final sourceText = raw['sourceText'];
    final translatedText = raw['translatedText'];
    final savedAt = raw['savedAt'];
    if (id is! String ||
        sourceCode is! String ||
        targetCode is! String ||
        sourceText is! String ||
        translatedText is! String ||
        savedAt is! int) {
      return null;
    }
    return FavoriteTranslation(
      id: id,
      sourceCode: sourceCode,
      targetCode: targetCode,
      sourceText: sourceText,
      translatedText: translatedText,
      savedAt: DateTime.fromMillisecondsSinceEpoch(savedAt),
    );
  }
}
