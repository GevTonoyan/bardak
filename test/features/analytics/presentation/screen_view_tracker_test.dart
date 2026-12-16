import 'package:bardak/features/analytics/domain/usecases/log_screen_view_usecase.dart';
import 'package:bardak/features/analytics/presentation/screen_view_tracker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockLogScreenViewUseCase extends Mock implements LogScreenViewUseCase {}

void main() {
  late _MockLogScreenViewUseCase logScreenView;
  late GoRouter router;

  setUp(() {
    logScreenView = _MockLogScreenViewUseCase();
    when(() => logScreenView(any())).thenAnswer((_) async {});
    router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          name: '/home',
          builder: (_, _) => const SizedBox(),
          routes: [
            GoRoute(
              path: 'settings',
              name: 'settings',
              builder: (_, _) => const SizedBox(),
            ),
            // Unnamed: tracked by its path.
            GoRoute(path: 'rules', builder: (_, _) => const SizedBox()),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
  });

  Future<ScreenViewTracker> pumpTracked(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    final tracker = ScreenViewTracker(
      router: router,
      logScreenViewUseCase: logScreenView,
    )..start();
    addTearDown(tracker.stop);
    return tracker;
  }

  testWidgets('logs the screen shown at start, named after its route', (
    tester,
  ) async {
    await pumpTracked(tester);

    verify(() => logScreenView('home')).called(1);
  });

  testWidgets('logs each screen opened, and the one gone back to', (
    tester,
  ) async {
    await pumpTracked(tester);

    router.goNamed('settings');
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();
    router.go('/home/rules');
    await tester.pumpAndSettle();

    verifyInOrder([
      () => logScreenView('home'),
      () => logScreenView('settings'),
      () => logScreenView('home'),
      () => logScreenView('rules'),
    ]);
  });

  testWidgets('logs a screen once, however often the router notifies', (
    tester,
  ) async {
    await pumpTracked(tester);

    router
      ..go('/home')
      ..refresh();
    await tester.pumpAndSettle();

    verify(() => logScreenView('home')).called(1);
  });

  testWidgets('stops logging once stopped', (tester) async {
    final tracker = await pumpTracked(tester);
    clearInteractions(logScreenView);

    tracker.stop();
    router.goNamed('settings');
    await tester.pumpAndSettle();

    verifyNever(() => logScreenView(any()));
  });
}
