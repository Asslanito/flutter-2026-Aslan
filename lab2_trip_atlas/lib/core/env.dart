abstract final class Env {
  static const host = String.fromEnvironment(
    'API_HOST',
    defaultValue: 'restcountries.conventus.de',
  );
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
  static const useFakes = bool.fromEnvironment('USE_FAKES');
  static const tripsHost = String.fromEnvironment('TRIPS_HOST');
}
