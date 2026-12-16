import 'package:bardak/features/games/alias/alias_settings/domain/entities/alias_mode.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/repositories/alias_settings_repository.dart';

/// Persists the selected game mode.
class UpdateAliasModeUseCase {
  const UpdateAliasModeUseCase(this._aliasSettingsRepository);

  final AliasSettingsRepository _aliasSettingsRepository;

  Future<bool> call(AliasMode aliasMode) =>
      _aliasSettingsRepository.updateAliasMode(aliasMode);
}
