import '../../domain/entities/conversation_session.dart';
import '../../domain/entities/conversation_turn.dart';
import '../../domain/services/conversation_services.dart';
import '../datasources/hive_conversation_data_source.dart';

/// Persists conversation records in the app's local Hive store.
class HiveConversationRepository implements ConversationRepository {
  final HiveConversationDataSource dataSource;

  const HiveConversationRepository({required this.dataSource});

  @override
  Future<void> startSession(ConversationSession session) =>
      dataSource.startSession(session);

  @override
  Future<void> saveTurn(String sessionId, ConversationTurn turn) =>
      dataSource.saveTurn(sessionId, turn);

  @override
  Future<void> endSession(ConversationSession session) =>
      dataSource.endSession(session);
}
