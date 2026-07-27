import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:agrimarket/data/app_data_provider.dart';
import 'package:agrimarket/data/navigation_controller.dart';
import 'package:agrimarket/data/settings_provider.dart';
import 'package:agrimarket/main.dart';

void main() {
  testWidgets('App loads splash branding', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AppDataProvider()),
          ChangeNotifierProvider(create: (_) => NavigationController()),
          ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ],
        child: const AgriMarketApp(),
      ),
    );
    expect(find.text('AgriMarket'), findsOneWidget);
  });
}
