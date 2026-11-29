import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/features/home/presentation/home_page.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('shows the branded placeholder home content', (tester) async {
    await pumpTestApp(tester, const HomePage());

    expect(find.text('Welcome to Habitchi'), findsOneWidget);
    expect(find.text('Build habits. Evolve yourself.'), findsOneWidget);
    expect(find.text('Your habit journey starts here'), findsOneWidget);
    expect(find.byType(Card), findsOneWidget);
  });
}
