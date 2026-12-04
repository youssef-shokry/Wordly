import 'package:hive_ce/hive.dart';

import '../../domain/entities/conversation_session.dart';
import '../../domain/entities/conversation_turn.dart';

/// Stores session and turn maps locally without requiring generated Hive types.
class HiveConversationDataSource {
  final Box<dynamic> box;

  const HiveConversationDataSource(this.box);

  String _key(String sessionId) => 'session:$sessionId';

  Future<void> startSession(ConversationSession session) => box.put(
    _key(session.id),
    {...session.toMap(), 'turns': <Map<String, Object?>>[]},
  );

  Future<void> saveTurn(String sessionId, ConversationTurn turn) async {
    final raw = box.get(_key(sessionId));
    if (raw is! Map) {
      throw StateError('The conversation session is no longer available.');
    }
    final session = Map<String, dynamic>.from(raw);
    final rawTurns = session['turns'];
    final turns = rawTurns is List ? List<dynamic>.from(rawTurns) : <dynamic>[];
    turns.add(turn.toMap());
    session['turns'] = turns;
    await box.put(_key(sessionId), session);
  }

  Future<void> endSession(ConversationSession session) async {
    final raw = box.get(_key(session.id));
    final existing = raw is Map
        ? Map<String, dynamic>.from(raw)
        : <String, dynamic>{...session.toMap(), 'turns': <dynamic>[]};
    await box.put(_key(session.id), {...existing, ...session.toMap()});
  }
}
