import 'package:bardak/features/games/alias/alias_settings/domain/repositories/alias_settings_repository.dart';

/// Persists whether skipping words is allowed.
class UpdateAliasAllowSkippingUseCase {
  const UpdateAliasAllowSkippingUseCase(this._aliasSettingsRepository);

  final AliasSettingsRepository _aliasSettingsRepository;

  Future<bool> call({required bool allowSkipping}) => _aliasSettingsRepository
      .updateAliasAllowSkipping(allowSkipping: allowSkipping);
}
