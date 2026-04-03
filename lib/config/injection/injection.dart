
import 'package:base_getx/config/injection/repo_module.dart';
import 'package:get_it/get_it.dart';

import 'local_module.dart';

class Injection {
  Injection._();

  static final locator = GetIt.instance;

  static Future<void> configDependencies() async {
    // await RouterModule.init(locator);
    await LocalModule.init(locator);
    await RepositoryModule.init(locator);
  }
}
