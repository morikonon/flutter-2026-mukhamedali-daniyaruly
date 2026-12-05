import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/settings/settings_model.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('dark mode and the shelf filter are written to prefs', () async {
    final prefs = SharedPreferencesAsync();
    final settings = SettingsModel(prefs);
    await settings.setDark(true);
    await settings.setShelfFilter(ReadingStatus.reading);
    expect(await prefs.getBool(SettingsModel.darkKey), isTrue);
    expect(await prefs.getString(SettingsModel.filterKey), 'reading');
  });

  test('clearing the filter removes the key', () async {
    final prefs = SharedPreferencesAsync();
    final settings = SettingsModel(prefs, shelfFilter: ReadingStatus.finished);
    await settings.setShelfFilter(null);
    expect(await prefs.getString(SettingsModel.filterKey), isNull);
  });
}
