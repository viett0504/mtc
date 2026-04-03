import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/sources/local/preference_source.dart';

class LocalModule {
  static Future<void> init(GetIt locator) async {
    final sharePreferences = await SharedPreferences.getInstance();
    locator.registerSingleton(PreferenceSource(sharePreferences));
  }
}