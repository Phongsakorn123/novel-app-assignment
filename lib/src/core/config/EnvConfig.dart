import 'package:flutter_dotenv/flutter_dotenv.dart' as env;

abstract final class EnvConfig {
  static const _defaultBaseUrl = 'https://gutendex.com';

  static String get apiBaseUrl => env.dotenv.isInitialized
      ? env.dotenv.env['GUTENDEX_BASE_URL'] ?? _defaultBaseUrl
      : _defaultBaseUrl;

  static Duration get connectTimeout => Duration(
    seconds: int.tryParse(env.dotenv.env['API_CONNECT_TIMEOUT'] ?? '') ?? 10,
  );

  static Duration get receiveTimeout => Duration(
    seconds: int.tryParse(env.dotenv.env['API_RECEIVE_TIMEOUT'] ?? '') ?? 20,
  );
}
