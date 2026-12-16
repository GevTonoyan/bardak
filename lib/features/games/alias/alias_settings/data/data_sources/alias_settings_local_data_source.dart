import 'package:bardak/features/games/alias/alias_settings/domain/entities/alias_mode.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/entities/alias_settings_entity.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists the Alias game settings in [SharedPreferences].
abstract interface class AliasSettingsLocalDataSource {
  /// Retrieves the game settings from shared preferences.
  AliasSettingsEntity getAliasSettings();

  Future<bool> updateAliasMode(AliasMode aliasMode);

  Future<bool> updateAliasRoundDuration(int roundDuration);

  Future<bool> updateAliasPointsToWin(int pointsToWin);

  Future<bool> updateAliasAllowSkipping({required bool allowSkipping});
}

class AliasSettingsLocalDataSourceImpl implements AliasSettingsLocalDataSource {
  const AliasSettingsLocalDataSourceImpl({required this._preferences});

  // Saved on players' phones under these names: renaming one resets
  // that setting for everyone.
  static const _aliasModeKey = 'game_mode';
  static const _roundDurationKey = 'round_duration';
  static const _pointsToWinKey = 'points_to_win';
  static const _allowSkippingKey = 'allow_skipping';
  static const _wordsPerCardKey = 'words_per_card';

  final SharedPreferences _preferences;

  @override
  AliasSettingsEntity getAliasSettings() {
    final aliasMode = _preferences.getString(_aliasModeKey);
    final roundDuration = _preferences.getInt(_roundDurationKey);
    final pointsToWin = _preferences.getInt(_pointsToWinKey);
    final allowSkipping = _preferences.getBool(_allowSkippingKey);
    final wordsPerCard = _preferences.getInt(_wordsPerCardKey);

    return const AliasSettingsEntity().copyWith(
      aliasMode: AliasMode.fromString(aliasMode),
      roundDuration: roundDuration,
      pointsToWin: pointsToWin,
      allowSkipping: allowSkipping,
      wordsPerCard: wordsPerCard,
    );
  }

  @override
  Future<bool> updateAliasMode(AliasMode aliasMode) {
    return _preferences.setString(_aliasModeKey, aliasMode.name);
  }

  @override
  Future<bool> updateAliasRoundDuration(int roundDuration) {
    return _preferences.setInt(_roundDurationKey, roundDuration);
  }

  @override
  Future<bool> updateAliasPointsToWin(int pointsToWin) {
    return _preferences.setInt(_pointsToWinKey, pointsToWin);
  }

  @override
  Future<bool> updateAliasAllowSkipping({required bool allowSkipping}) {
    return _preferences.setBool(_allowSkippingKey, allowSkipping);
  }
}
