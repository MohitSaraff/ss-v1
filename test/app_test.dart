import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sampatti_bazar/main.dart';

void main() {
  testWidgets('App starts without fatal errors', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: SampattiBazarApp()));
    await tester.pumpAndSettle();
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
