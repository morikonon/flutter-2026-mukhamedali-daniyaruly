import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/fake_failure.dart';
import 'package:reading_tracker/features/goals/fake_session_repository.dart';
import 'package:reading_tracker/features/goals/goal_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  final today = DateTime(2026, 12, 3, 12);
  late SharedPreferencesAsync prefs;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    prefs = SharedPreferencesAsync();
  });

  GoalModel modelWith({FakeFailure? failure}) => GoalModel(
    FakeSessionRepository(failure: failure, today: today),
    prefs,
    clock: () => today,
  );

  test('load → this week has only the recent session', () async {
    final model = modelWith();
    await model.load();
    expect(model.sessions.length, 2);
    expect(model.week.pages, 30);
  });

  test('load → NoConnection is the error state', () async {
    final model = modelWith(
      failure: FakeFailure()..next = const NoConnectionException(),
    );
    await model.load();
    expect(model.error, isA<NoConnectionException>());
  });

  test('log adds pages to this week; setGoal survives in prefs', () async {
    final model = modelWith();
    await model.load();
    await model.log(20, bookTitle: 'Dune');
    expect(model.week.pages, 50);
    await model.setGoal(200);
    expect(await prefs.getInt(GoalModel.goalKey), 200);
    expect(model.week.progress, 0.25);
  });
}
