import 'package:bardak/features/games/alias/alias_settings/data/data_sources/alias_settings_local_data_source.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/entities/alias_mode.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/entities/alias_settings_entity.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/repositories/alias_settings_repository.dart';

class AliasSettingsRepositoryImpl implements AliasSettingsRepository {
  const AliasSettingsRepositoryImpl({required this._dataSource});

  final AliasSettingsLocalDataSource _dataSource;

  @override
  AliasSettingsEntity getAliasSettings() => _dataSource.getAliasSettings();

  @override
  Future<bool> updateAliasMode(AliasMode aliasMode) =>
      _dataSource.updateAliasMode(aliasMode);

  @override
  Future<bool> updateAliasRoundDuration(int roundDuration) =>
      _dataSource.updateAliasRoundDuration(roundDuration);

  @override
  Future<bool> updateAliasPointsToWin(int pointsToWin) =>
      _dataSource.updateAliasPointsToWin(pointsToWin);

  @override
  Future<bool> updateAliasAllowSkipping({required bool allowSkipping}) =>
      _dataSource.updateAliasAllowSkipping(allowSkipping: allowSkipping);
}
