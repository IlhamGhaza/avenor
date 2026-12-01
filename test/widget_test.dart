import 'package:avenor/app/avenor_app.dart';
import 'package:avenor/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('AvenorApp renders flavor name and dev ribbon', (tester) async {
    final config = AppConfig(
      flavor: AppFlavor.field,
      environment: AppEnvironment.dev,
      apiBaseUrl: Uri.parse('http://localhost:8080'),
      useFakeApi: false,
      enableHttpLogs: false,
    );

    await tester.pumpWidget(AvenorApp(config: config));
    expect(find.text('AVENOR Field DEV'), findsOneWidget);
    expect(find.text('DEV'), findsOneWidget);
  });
}
