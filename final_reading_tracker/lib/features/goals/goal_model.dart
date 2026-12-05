import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/api/api_exception.dart';
import 'reading_session.dart';
import 'session_repository.dart';
import 'week_progress.dart';

// Недельная цель: число страниц в shared_preferences (маленькая настройка),
// а сами сессии — на сервере, потому что это данные пользователя.
class GoalModel extends ChangeNotifier {
  GoalModel(
    this._repo,
    this._prefs, {
    this.goal = defaultGoal,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const defaultGoal = 100;
  static const goalKey = 'weeklyGoal';

  final SessionRepository _repo;
  final SharedPreferencesAsync _prefs;
  // Часы передаются снаружи, чтобы тест мог «остановить время».
  final DateTime Function() _clock;
  bool _disposed = false;

  int goal;
  List<ReadingSession> sessions = const [];
  bool loading = false;
  ApiException? error;
  ApiException? refreshError;

  WeekProgress get week => WeekProgress.of(sessions, goal, _clock());

  Future<void> load() async {
    loading = true;
    error = null;
    refreshError = null;
    _notify();
    try {
      sessions = await _repo.getAll();
    } on ApiException catch (e) {
      if (sessions.isEmpty) {
        error = e;
      } else {
        refreshError = e;
      }
    }
    loading = false;
    _notify();
  }

  Future<void> setGoal(int pages) async {
    goal = pages;
    _notify();
    await _prefs.setInt(goalKey, pages);
  }

  Future<void> log(int pages, {String? bookTitle}) async {
    final saved = await _repo.create(
      ReadingSession(
        id: '',
        pages: pages,
        date: _clock(),
        bookTitle: bookTitle,
      ),
    );
    sessions = [...sessions, saved];
    _notify();
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    sessions = [
      for (final s in sessions)
        if (s.id != id) s,
    ];
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
