/// Application binary flavor.
///
/// Flavors are packaging only (ADR-002), never an authorization mechanism.
enum AppFlavor {
  field('field'),
  admin('admin');

  const AppFlavor(this.wireValue);

  /// Header value sent in `X-Client-App`.
  final String wireValue;
}

/// Deployment environment.
enum AppEnvironment {
  dev('DEV'),
  staging('STG'),
  prod('');

  const AppEnvironment(this.ribbonLabel);

  /// Short label shown on the environment ribbon for non-prod builds.
  final String ribbonLabel;

  bool get showRibbon => this != AppEnvironment.prod;
}

/// Immutable runtime configuration loaded from `--dart-define-from-file`.
final class AppConfig {
  const AppConfig({
    required this.flavor,
    required this.environment,
    required this.apiBaseUrl,
    required this.useFakeApi,
    required this.enableHttpLogs,
    this.sentryDsn = '',
    this.appVersion = '1.0.0+1',
    this.tlsCertPins = const [],
  });

  final AppFlavor flavor;
  final AppEnvironment environment;
  final Uri apiBaseUrl;
  final bool useFakeApi;
  final bool enableHttpLogs;
  final String sentryDsn;
  final String appVersion;
  final List<String> tlsCertPins;

  String get variantName => '${flavor.name}${_capitalize(environment.name)}';

  String get appDisplayName {
    final base = flavor == AppFlavor.field ? 'AVENOR Field' : 'AVENOR Admin';
    return environment.showRibbon ? '$base ${environment.ribbonLabel}' : base;
  }

  /// Parses compile-time `--dart-define` / `--dart-define-from-file` values.
  static AppConfig fromEnvironment(AppFlavor flavor) {
    const envRaw = String.fromEnvironment('ENV', defaultValue: 'dev');
    const urlRaw = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://10.0.2.2:8080',
    );
    const fake = bool.fromEnvironment('USE_FAKE_API');
    const dsn = String.fromEnvironment('SENTRY_DSN');
    const version = String.fromEnvironment(
      'APP_VERSION',
      defaultValue: '1.0.0+1',
    );
    const pinsRaw = String.fromEnvironment('TLS_CERT_PINS');

    final environment = AppEnvironment.values.byName(envRaw);
    if (fake && environment != AppEnvironment.dev) {
      throw StateError('Fake API is only allowed in dev (ADR-009).');
    }

    final pins = pinsRaw
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    return AppConfig(
      flavor: flavor,
      environment: environment,
      apiBaseUrl: Uri.parse(urlRaw),
      useFakeApi: fake,
      enableHttpLogs: environment == AppEnvironment.dev,
      sentryDsn: dsn,
      appVersion: version,
      tlsCertPins: pins,
    );
  }

  static String _capitalize(String value) =>
      value.isEmpty ? value : '${value[0].toUpperCase()}${value.substring(1)}';
}
