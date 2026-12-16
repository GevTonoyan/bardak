import 'package:bardak/features/games/alias/alias_settings/domain/repositories/alias_settings_repository.dart';

/// Persists the points required to win.
class UpdateAliasPointsToWinUseCase {
  const UpdateAliasPointsToWinUseCase(this._aliasSettingsRepository);

  final AliasSettingsRepository _aliasSettingsRepository;

  Future<bool> call(int pointsToWin) =>
      _aliasSettingsRepository.updateAliasPointsToWin(pointsToWin);
}
