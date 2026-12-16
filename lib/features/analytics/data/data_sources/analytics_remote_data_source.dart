import 'package:firebase_analytics/firebase_analytics.dart';

/// Sends to Google Analytics for Firebase.
abstract interface class AnalyticsRemoteDataSource {
  Future<void> logEvent(String name, Map<String, Object> parameters);

  Future<void> logScreenView(String screenName);

  Future<void> updateAnalyticsEnabled({required bool isEnabled});
}

class AnalyticsRemoteDataSourceImpl implements AnalyticsRemoteDataSource {
  AnalyticsRemoteDataSourceImpl({required this._analytics});

  final FirebaseAnalytics _analytics;

  @override
  Future<void> logEvent(String name, Map<String, Object> parameters) =>
      _analytics.logEvent(
        name: name,
        parameters: {
          // Analytics takes only strings and numbers.
          for (final MapEntry(:key, :value) in parameters.entries)
            key: value is bool ? '$value' : value,
        },
      );

  @override
  Future<void> logScreenView(String screenName) =>
      _analytics.logScreenView(screenName: screenName);

  @override
  Future<void> updateAnalyticsEnabled({required bool isEnabled}) =>
      _analytics.setAnalyticsCollectionEnabled(isEnabled);
}
