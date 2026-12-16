import 'package:bardak/core/di/di.dart';
import 'package:bardak/features/games/alias/alias_settings/data/data_sources/alias_settings_local_data_source.dart';
import 'package:bardak/features/games/alias/alias_settings/data/repositories/alias_settings_repository_impl.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/repositories/alias_settings_repository.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/usecases/get_alias_settings_usecase.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/usecases/update_alias_allow_skipping_usecase.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/usecases/update_alias_mode_usecase.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/usecases/update_alias_points_to_win_usecase.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/usecases/update_alias_round_duration_usecase.dart';

void injectAliasSettingsScope() {
  if (sl.isRegistered<AliasSettingsRepository>()) return;

  sl
    ..registerLazySingleton<GetAliasSettingsUseCase>(
      () => GetAliasSettingsUseCase(sl()),
    )
    ..registerLazySingleton<UpdateAliasModeUseCase>(
      () => UpdateAliasModeUseCase(sl()),
    )
    ..registerLazySingleton<UpdateAliasRoundDurationUseCase>(
      () => UpdateAliasRoundDurationUseCase(sl()),
    )
    ..registerLazySingleton<UpdateAliasPointsToWinUseCase>(
      () => UpdateAliasPointsToWinUseCase(sl()),
    )
    ..registerLazySingleton<UpdateAliasAllowSkippingUseCase>(
      () => UpdateAliasAllowSkippingUseCase(sl()),
    )
    ..registerLazySingleton<AliasSettingsRepository>(
      () => AliasSettingsRepositoryImpl(dataSource: sl()),
    )
    ..registerLazySingleton<AliasSettingsLocalDataSource>(
      () => AliasSettingsLocalDataSourceImpl(preferences: sl()),
    );
}
