import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:travel_planner/features/settings/settings_model.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('dark mode and region survive a "restart"', () async {
    final prefs = SharedPreferencesAsync();
    final settings = SettingsModel(prefs, dark: false);
    await settings.setDark(true);
    await settings.setRegion('Europe');
    expect(await prefs.getBool(SettingsModel.darkKey), isTrue);
    expect(await prefs.getString(SettingsModel.regionKey), 'Europe');
  });

  test('region back to "All" removes the key', () async {
    final prefs = SharedPreferencesAsync();
    final settings = SettingsModel(prefs, dark: false, region: 'Asia');
    await settings.setRegion(null);
    expect(await prefs.getString(SettingsModel.regionKey), isNull);
  });
}
