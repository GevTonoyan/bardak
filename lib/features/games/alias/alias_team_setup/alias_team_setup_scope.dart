import 'package:bardak/core/di/di.dart';
import 'package:bardak/features/games/alias/alias_team_setup/data/data_sources/alias_team_setup_local_data_source.dart';
import 'package:bardak/features/games/alias/alias_team_setup/data/repositories/alias_team_setup_repository_impl.dart';
import 'package:bardak/features/games/alias/alias_team_setup/domain/repositories/alias_team_setup_repository.dart';
import 'package:bardak/features/games/alias/alias_team_setup/domain/usecases/get_predefined_alias_team_names_usecase.dart';

void injectAliasTeamSetupScope() {
  if (sl.isRegistered<AliasTeamSetupRepository>()) return;

  sl
    ..registerLazySingleton<GetPredefinedAliasTeamNamesUseCase>(
      () => GetPredefinedAliasTeamNamesUseCase(sl()),
    )
    ..registerLazySingleton<AliasTeamSetupRepository>(
      () => AliasTeamSetupRepositoryImpl(localDataSource: sl()),
    )
    ..registerLazySingleton<AliasTeamSetupLocalDataSource>(
      () => const AliasTeamSetupLocalDataSourceImpl(),
    );
}
