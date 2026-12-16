import 'package:bardak/features/games/alias/alias_settings/domain/entities/alias_mode.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/entities/alias_settings_entity.dart';

/// Contract for reading and persisting the Alias game settings.
abstract interface class AliasSettingsRepository {
  /// Retrieves the currently stored game settings.
  AliasSettingsEntity getAliasSettings();

  /// Persists the selected game mode.
  Future<bool> updateAliasMode(AliasMode aliasMode);

  /// Persists the round duration in seconds.
  Future<bool> updateAliasRoundDuration(int roundDuration);

  /// Persists the points required to win.
  Future<bool> updateAliasPointsToWin(int pointsToWin);

  /// Persists whether skipping words is allowed.
  Future<bool> updateAliasAllowSkipping({required bool allowSkipping});
}
