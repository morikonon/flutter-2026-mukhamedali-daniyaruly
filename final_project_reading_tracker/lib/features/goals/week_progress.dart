import 'reading_session.dart';

// Итог текущей недели (с понедельника): считается в модели, экран только рисует.
class WeekProgress {
  const WeekProgress({
    required this.pages,
    required this.goal,
    required this.sessions,
    required this.daysLeft,
  });

  final int pages;
  final int goal;
  final List<ReadingSession> sessions;
  final int daysLeft;

  double get progress => goal <= 0 ? 0 : (pages / goal).clamp(0, 1).toDouble();
  int get pagesLeft => pages >= goal ? 0 : goal - pages;
  bool get reached => goal > 0 && pages >= goal;

  factory WeekProgress.of(List<ReadingSession> all, int goal, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final nextMonday = monday.add(const Duration(days: 7));
    final week = [
      for (final s in all)
        if (!s.date.isBefore(monday) && s.date.isBefore(nextMonday)) s,
    ]..sort((a, b) => b.date.compareTo(a.date));
    return WeekProgress(
      pages: week.fold(0, (sum, s) => sum + s.pages),
      goal: goal,
      sessions: week,
      daysLeft: 7 - today.weekday,
    );
  }
}
