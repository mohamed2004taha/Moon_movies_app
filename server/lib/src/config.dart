import 'dart:io';

/// Server settings, read from the environment with `.env` as a fallback.
class Config {
  const Config({
    required this.tmdbToken,
    this.port = 8080,
    this.allowedOrigins = const ['*'],
    this.language = 'en-US',
  });

  final String tmdbToken;
  final int port;
  final List<String> allowedOrigins;
  final String language;

  factory Config.load({String envFile = '.env'}) {
    final values = <String, String>{..._readEnvFile(envFile)};
    values.addAll(Platform.environment);
    String? get(String key) {
      final value = values[key]?.trim();
      return value == null || value.isEmpty ? null : value;
    }

    final token = get('TMDB_TOKEN');
    if (token == null) {
      throw StateError(
        'TMDB_TOKEN is not set. Copy .env.example to .env and add your TMDB key.',
      );
    }
    return Config(
      tmdbToken: token,
      port: int.tryParse(get('PORT') ?? '') ?? 8080,
      allowedOrigins: (get('ALLOWED_ORIGINS') ?? '*')
          .split(',')
          .map((origin) => origin.trim())
          .where((origin) => origin.isNotEmpty)
          .toList(),
      language: get('TMDB_LANGUAGE') ?? 'en-US',
    );
  }

  static Map<String, String> _readEnvFile(String path) {
    final file = File(path);
    if (!file.existsSync()) return const {};
    final values = <String, String>{};
    for (final line in file.readAsLinesSync()) {
      final trimmed = line.trim();
      if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
      final index = trimmed.indexOf('=');
      if (index <= 0) continue;
      var value = trimmed.substring(index + 1).trim();
      if (value.length >= 2 &&
          (value.startsWith('"') && value.endsWith('"') ||
              value.startsWith("'") && value.endsWith("'"))) {
        value = value.substring(1, value.length - 1);
      }
      values[trimmed.substring(0, index).trim()] = value;
    }
    return values;
  }
}
