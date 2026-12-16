import 'package:bardak/core/localizations/app_locale.dart';
import 'package:bardak/features/games/alias/alias_team_setup/data/data_sources/alias_team_setup_local_data_source.dart';
import 'package:bardak/features/games/alias/alias_team_setup/domain/repositories/alias_team_setup_repository.dart';

/// [AliasTeamSetupRepository] that delegates to the data source.
class AliasTeamSetupRepositoryImpl implements AliasTeamSetupRepository {
  const AliasTeamSetupRepositoryImpl({required this._localDataSource});

  final AliasTeamSetupLocalDataSource _localDataSource;

  @override
  Map<AppLocale, Set<String>> getPredefinedAliasTeamNames() {
    return _localDataSource.getPredefinedAliasTeamNames();
  }
}
