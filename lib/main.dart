import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'src/app/App.dart';
import 'src/app/di/AppDependencies.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load(
      fileName: const String.fromEnvironment('APP_ENV') == 'prod'
          ? 'env/.env.prod'
          : 'env/.env.dev',
    );
  } catch (_) {
  }
  runApp(NovelApp(dependencies: AppDependencies()));
}
