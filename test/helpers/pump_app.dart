import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Pumps a widget inside a minimal MaterialApp for widget tests.
Future<void> pumpTestApp(WidgetTester tester, Widget child) {
  return tester.pumpWidget(MaterialApp(home: child));
}
