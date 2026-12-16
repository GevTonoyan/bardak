import 'package:bardak/features/analytics/domain/entities/analytics_event.dart';

/// Counts what players do in the app.
///
/// Never fails: a lost analytics event must not break the app.
abstract interface class AnalyticsRepository {
  Future<void> logEvent(AnalyticsEvent event);

  /// Records that the player opened the screen named [screenName].
  Future<void> logScreenView(String screenName);

  /// Turns sending to analytics on or off. Remembered across launches.
  Future<void> updateAnalyticsEnabled({required bool isEnabled});
}
