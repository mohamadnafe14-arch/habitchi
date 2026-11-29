import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/app/router/route_names.dart';
import 'package:habitchi/app/router/route_section.dart';

void main() {
  test('exact destination paths resolve to themselves', () {
    expect(routeSection(RouteNames.habits), RouteNames.habits);
  });

  test('nested habit paths resolve to the habits section', () {
    expect(routeSection(RouteNames.habitCreate), RouteNames.habits);
    expect(routeSection('/habits/habit-1/edit'), RouteNames.habits);
  });

  test('unknown paths fall back to home', () {
    expect(routeSection('/unknown'), RouteNames.home);
  });
}
