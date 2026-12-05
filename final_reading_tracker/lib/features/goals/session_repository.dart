import 'reading_session.dart';

abstract interface class SessionRepository {
  Future<List<ReadingSession>> getAll();
  Future<ReadingSession> create(ReadingSession draft);
  Future<void> delete(String id);
}
