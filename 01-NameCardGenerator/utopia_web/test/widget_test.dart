// Widget smoke test: confirms the top-level UTOPIA widget mounts and creates the expected MaterialApp shell.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:utopia_web/app/app.dart';

void main() {
  testWidgets('UTOPIA application renders successfully', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const UtopiaApp());

    expect(find.byType(UtopiaApp), findsOneWidget);
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
