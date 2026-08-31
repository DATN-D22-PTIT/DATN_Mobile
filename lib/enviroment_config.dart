import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConfig {
  static bool get USE_PROXY => dotenv.env['USE_PROXY'] == 'TRUE';
  static String get PROXY_HOST => dotenv.env['PROXY_HOST'] ?? '';
  static int get PROXY_PORT =>
      int.tryParse(dotenv.env['PROXY_PORT'] ?? '9090') ?? 9090;
}
