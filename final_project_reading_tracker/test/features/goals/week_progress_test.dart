import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/goals/reading_session.dart';
import 'package:reading_tracker/features/goals/week_progress.dart';

void main() {
  // Четверг, 3 декабря 2026: неделя — с понедельника 30 ноября.
  final thursday = DateTime(2026, 12, 3, 15);

  ReadingSession s(String id, int pages, DateTime date) =>
      ReadingSession(id: id, pages: pages, date: date);

  test('counts only sessions from Monday of this week', () {
    final week = WeekProgress.of(
      [
        s('1', 30, DateTime(2026, 11, 30, 8)),
        s('2', 20, DateTime(2026, 12, 3, 9)),
        s('3', 99, DateTime(2026, 11, 29, 23)),
        s('4', 99, DateTime(2026, 12, 7)),
      ],
      100,
      thursday,
    );
    expect((week.pages, week.pagesLeft, week.daysLeft), (50, 50, 3));
    expect(week.progress, 0.5);
    expect(week.sessions.first.id, '2');
  });

  test('progress is capped at 1 and the goal counts as reached', () {
    final week = WeekProgress.of([s('1', 150, thursday)], 100, thursday);
    expect((week.progress, week.reached, week.pagesLeft), (1.0, true, 0));
  });
}
