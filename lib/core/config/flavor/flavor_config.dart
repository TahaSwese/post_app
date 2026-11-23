enum Flavor { dev, prod }

class FlavorConfig {
  final Flavor flavor;
  final String baseUrl;

  static FlavorConfig? _instance;

  FlavorConfig._({required this.flavor, required this.baseUrl});

  static void initialize({required Flavor flavor, required String baseUrl}) {
    _instance = FlavorConfig._(flavor: flavor, baseUrl: baseUrl);
  }

  static FlavorConfig get instance {
    if (_instance == null) {
      throw StateError(
        'FlavorConfig is not initialized. Call initialize() before accessing.',
      );
    }
    return _instance!;
  }

  static bool get isDev => instance.flavor == Flavor.dev;
  static bool get isProd => instance.flavor == Flavor.prod;
}
