import 'package:bardak/features/analytics/data/data_sources/analytics_remote_data_source.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockFirebaseAnalytics extends Mock implements FirebaseAnalytics {}

void main() {
  late _MockFirebaseAnalytics analytics;
  late AnalyticsRemoteDataSourceImpl dataSource;

  setUp(() {
    analytics = _MockFirebaseAnalytics();
    dataSource = AnalyticsRemoteDataSourceImpl(analytics: analytics);
    when(
      () => analytics.logEvent(
        name: any(named: 'name'),
        parameters: any(named: 'parameters'),
      ),
    ).thenAnswer((_) async {});
  });

  test('sends booleans as strings, which analytics can take', () async {
    await dataSource.logEvent('game_finished', {
      'game': 'alias',
      'rounds': 3,
      'is_online': true,
    });

    verify(
      () => analytics.logEvent(
        name: 'game_finished',
        parameters: {'game': 'alias', 'rounds': 3, 'is_online': 'true'},
      ),
    ).called(1);
  });
}
