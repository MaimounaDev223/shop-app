class AppConfig {
  // Dans Chrome, le serveur Laravel est sur cette adresse.
  // Pour changer : flutter run -d chrome --dart-define=API_URL=http://autre-adresse/api
  static const apiBaseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://127.0.0.1:8000/api',
  );
}