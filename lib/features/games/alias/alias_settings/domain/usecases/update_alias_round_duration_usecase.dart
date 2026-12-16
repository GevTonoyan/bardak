import 'package:bardak/features/games/alias/alias_settings/domain/repositories/alias_settings_repository.dart';

/// Persists the round duration in seconds.
class UpdateAliasRoundDurationUseCase {
  const UpdateAliasRoundDurationUseCase(this._aliasSettingsRepository);

  final AliasSettingsRepository _aliasSettingsRepository;

  Future<bool> call(int roundDuration) =>
      _aliasSettingsRepository.updateAliasRoundDuration(roundDuration);
}
