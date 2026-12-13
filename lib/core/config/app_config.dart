enum AppEnvironment { dev, prod }

class AppConfig {
  final AppEnvironment environment;
  final String appTitle;
  final bool enableLogging;
  final bool showDebugBanner;

  const AppConfig._({
    required this.environment,
    required this.appTitle,
    required this.enableLogging,
    required this.showDebugBanner,
  });

  static AppConfig _instance = const AppConfig._(
    environment: AppEnvironment.prod,
    appTitle: 'EasyDay',
    enableLogging: false,
    showDebugBanner: false,
  );

  static AppConfig get instance => _instance;

  bool get isDev => environment == AppEnvironment.dev;

  static void initDev() {
    _instance = const AppConfig._(
      environment: AppEnvironment.dev,
      appTitle: 'EasyDay Dev',
      enableLogging: true,
      showDebugBanner: true,
    );
  }

  static void initProd() {
    _instance = const AppConfig._(
      environment: AppEnvironment.prod,
      appTitle: 'EasyDay',
      enableLogging: false,
      showDebugBanner: false,
    );
  }
}