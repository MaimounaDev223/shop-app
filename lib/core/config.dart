class AppConfig {
  // Dans Chrome, le serveur Laravel est sur cette adresse.
  // Pour changer : flutter run -d chrome --dart-define=API_URL=http://autre-adresse/api
  static const apiBaseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://127.0.0.1:8000/api',
  );

  static String get serverUrl =>
      apiBaseUrl.replaceFirst(RegExp(r'/api/?$'), '');

  /// Une adresse complète (https://...) est utilisée telle quelle.
  /// Sinon, c'est un fichier enregistré par Laravel sur le disque public.
  static String? imageUrl(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    return '$serverUrl/storage/$path';
  }
}