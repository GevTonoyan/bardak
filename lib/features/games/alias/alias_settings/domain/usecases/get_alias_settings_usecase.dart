import 'package:bardak/features/games/alias/alias_settings/domain/entities/alias_settings_entity.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/repositories/alias_settings_repository.dart';

/// Reads the stored game settings.
class GetAliasSettingsUseCase {
  const GetAliasSettingsUseCase(this._aliasSettingsRepository);

  final AliasSettingsRepository _aliasSettingsRepository;

  AliasSettingsEntity call() => _aliasSettingsRepository.getAliasSettings();
}
