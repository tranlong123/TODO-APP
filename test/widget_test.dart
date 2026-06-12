import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_task/presentation/splash/pages/splash_page.dart';

void main() {
  testWidgets('SplashPage hiển thị tên app', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplashPage()));
    expect(find.text('Team Task'), findsOneWidget);
  });
}
