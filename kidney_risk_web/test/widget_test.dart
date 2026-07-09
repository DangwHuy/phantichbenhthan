import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kidney_risk_web/main.dart';
import 'package:kidney_risk_web/providers/locale_provider.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('App starts on dashboard', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 1000));
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => LocaleProvider(),
        child: const KidneyRiskApp(),
      ),
    );

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);

    await tester.binding.setSurfaceSize(null);
  });
}
