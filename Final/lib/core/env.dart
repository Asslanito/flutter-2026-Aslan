abstract final class Env {
  static const fake = bool.fromEnvironment('USE_FAKES');
  static const name = String.fromEnvironment(
    'ENVIRONMENT',
    defaultValue: 'campus',
  );
  static const catalogue = 'https://api.tvmaze.com';
  static const collection = String.fromEnvironment(
    'CRUD_URL',
    defaultValue: 'http://10.0.2.2:3001',
  );
  static const version = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '1.1.0+2',
  );
}
