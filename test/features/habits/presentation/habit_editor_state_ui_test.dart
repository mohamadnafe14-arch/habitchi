import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:habitchi/core/errors/validation_failure.dart';
import 'package:habitchi/features/habits/data/habit_failure.dart';
import 'package:habitchi/features/habits/presentation/habit_editor_cubit.dart';
import 'package:habitchi/features/habits/presentation/habit_editor_page.dart';
import 'package:habitchi/features/habits/presentation/habit_editor_state.dart';
import 'package:habitchi/features/habits/presentation/habit_list_cubit.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_habit_repository.dart';
import '../../../helpers/habit_test_data.dart';
import '../../../helpers/pump_app.dart';

Widget _page(HabitEditorCubit editor, {String id = 'habit-1'}) {
  return MultiBlocProvider(
    providers: <BlocProvider<dynamic>>[
      BlocProvider<HabitEditorCubit>.value(value: editor),
      BlocProvider<HabitListCubit>.value(
        value: HabitListCubit(FakeHabitRepository()),
      ),
    ],
    child: HabitEditorPage(id: id, edit: true),
  );
}

void main() {
  testWidgets('missing edit id shows the missing view', (tester) async {
    final repository = FakeHabitRepository()
      ..readFailure = const HabitNotFoundFailure('missing');
    final editor = HabitEditorCubit(repository);
    await editor.startEdit('missing');

    await pumpTestApp(tester, _page(editor, id: 'missing'));

    expect(find.text('This habit no longer exists.'), findsOneWidget);
    expect(find.text('Back to habits'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('tapping Retry performs a new read', (tester) async {
    final repository = FakeHabitRepository([validHabit()])
      ..readFailure = const ValidationFailure('Missing habit.');
    final editor = HabitEditorCubit(repository);
    await editor.startEdit('habit-1');
    expect(editor.state.status, HabitEditorStatus.loadFailure);
    repository.readFailure = null;

    await pumpTestApp(tester, _page(editor));
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(repository.readCalls, 2);
    expect(editor.state.status, HabitEditorStatus.editing);
  });

  testWidgets('Back to habits leaves an invalid edit route', (tester) async {
    final repository = FakeHabitRepository()
      ..readFailure = const HabitNotFoundFailure('missing');
    final editor = HabitEditorCubit(repository);
    await editor.startEdit('missing');
    final router = GoRouter(
      initialLocation: '/habits/missing/edit',
      routes: <RouteBase>[
        GoRoute(
          path: '/habits',
          builder: (context, state) => const Text('habits'),
        ),
        GoRoute(
          path: '/habits/:id/edit',
          builder: (context, state) =>
              _page(editor, id: state.pathParameters['id']!),
        ),
      ],
    );

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Back to habits'));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/habits');
  });
}
