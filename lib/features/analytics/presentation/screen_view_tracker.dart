import 'dart:async';

import 'package:bardak/features/analytics/domain/usecases/log_screen_view_usecase.dart';
import 'package:go_router/go_router.dart';

/// Logs a screen view each time the router lands on a different screen, on
/// the way back included.
///
/// A screen is named after its route, so a new route is tracked without
/// any change here. Sheets and dialogs are not screens and are not tracked.
class ScreenViewTracker {
  ScreenViewTracker({
    required this._router,
    required this._logScreenViewUseCase,
  });

  final GoRouter _router;
  final LogScreenViewUseCase _logScreenViewUseCase;

  String? _lastScreen;

  /// Logs the screen shown now, then every screen after it.
  void start() {
    _router.routerDelegate.addListener(_onRouteChanged);
    _onRouteChanged();
  }

  void stop() => _router.routerDelegate.removeListener(_onRouteChanged);

  void _onRouteChanged() {
    final route = _router.routerDelegate.currentConfiguration.lastOrNull?.route;
    if (route == null) return;
    final screen = _screenName(route.name ?? route.path);
    // The delegate also notifies when the same screen is shown again,
    // as on a redirect to where the player already is.
    if (screen == _lastScreen) return;
    _lastScreen = screen;
    unawaited(_logScreenViewUseCase(screen));
  }

  /// `/sudokuSettings` → `sudokuSettings`.
  static String _screenName(String route) =>
      route.startsWith('/') ? route.substring(1) : route;
}
