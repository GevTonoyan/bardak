import 'package:bardak/features/analytics/data/data_sources/analytics_local_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('no game is finished at first, then the count is kept', () async {
    SharedPreferences.setMockInitialValues({});
    final dataSource = AnalyticsLocalDataSourceImpl(
      preferences: await SharedPreferences.getInstance(),
    );

    expect(dataSource.getGamesFinished(), 0);
    await dataSource.updateGamesFinished(4);
    expect(dataSource.getGamesFinished(), 4);
  });
}
