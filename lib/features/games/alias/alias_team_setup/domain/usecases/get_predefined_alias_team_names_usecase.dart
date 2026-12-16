import 'package:bardak/core/localizations/app_locale.dart';
import 'package:bardak/features/games/alias/alias_team_setup/domain/repositories/alias_team_setup_repository.dart';

/// Returns all predefined team names grouped by [AppLocale].
class GetPredefinedAliasTeamNamesUseCase {
  const GetPredefinedAliasTeamNamesUseCase(this._aliasTeamSetupRepository);

  final AliasTeamSetupRepository _aliasTeamSetupRepository;

  Map<AppLocale, Set<String>> call() {
    return _aliasTeamSetupRepository.getPredefinedAliasTeamNames();
  }
}
