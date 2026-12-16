import 'package:bardak/features/games/alias/alias_settings/data/data_sources/alias_settings_local_data_source.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/entities/alias_mode.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/entities/alias_settings_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AliasSettingsLocalDataSourceImpl dataSource;

  setUp(() async {
    SharedPreferences.setMockInitialValues(const {});
    dataSource = AliasSettingsLocalDataSourceImpl(
      preferences: await SharedPreferences.getInstance(),
    );
  });

  test('returns the entity defaults when nothing is stored', () {
    expect(dataSource.getAliasSettings(), const AliasSettingsEntity());
  });

  test('updates round-trip through getAliasSettings', () async {
    await dataSource.updateAliasMode(AliasMode.singleWord);
    await dataSource.updateAliasRoundDuration(90);
    await dataSource.updateAliasPointsToWin(100);
    await dataSource.updateAliasAllowSkipping(allowSkipping: false);

    expect(
      dataSource.getAliasSettings(),
      const AliasSettingsEntity(
        aliasMode: AliasMode.singleWord,
        roundDuration: 90,
        pointsToWin: 100,
        allowSkipping: false,
      ),
    );
  });
}
