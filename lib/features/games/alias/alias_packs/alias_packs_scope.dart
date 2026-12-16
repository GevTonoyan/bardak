import 'package:bardak/core/di/di.dart';
import 'package:bardak/features/games/alias/alias_packs/data/data_sources/alias_packs_local_data_source.dart';
import 'package:bardak/features/games/alias/alias_packs/data/data_sources/alias_packs_remote_data_source.dart';
import 'package:bardak/features/games/alias/alias_packs/data/repositories/alias_packs_repository_impl.dart';
import 'package:bardak/features/games/alias/alias_packs/domain/repositories/alias_packs_repository.dart';
import 'package:bardak/features/games/alias/alias_packs/domain/usecases/are_alias_packs_cached_usecase.dart';
import 'package:bardak/features/games/alias/alias_packs/domain/usecases/download_alias_packs_usecase.dart';
import 'package:bardak/features/games/alias/alias_packs/domain/usecases/get_alias_packs_usecase.dart';
import 'package:bardak/features/games/alias/alias_packs/domain/usecases/get_fallback_alias_packs_usecase.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void injectAliasPacksScope() {
  if (sl.isRegistered<AliasPacksRepository>()) return;

  sl
    ..registerLazySingleton<GetAliasPacksUseCase>(
      () => GetAliasPacksUseCase(sl()),
    )
    ..registerLazySingleton<GetFallbackAliasPacksUseCase>(
      () => GetFallbackAliasPacksUseCase(sl()),
    )
    ..registerLazySingleton<AreAliasPacksCachedUseCase>(
      () => AreAliasPacksCachedUseCase(sl()),
    )
    ..registerLazySingleton<DownloadAliasPacksUseCase>(
      () => DownloadAliasPacksUseCase(sl()),
    )
    ..registerLazySingleton<AliasPacksRepository>(
      () => AliasPacksRepositoryImpl(
        localDataSource: sl(),
        remoteDataSource: sl(),
      ),
    )
    ..registerLazySingleton<AliasPacksLocalDataSource>(
      () => AliasPacksLocalDataSourceImpl(preferences: sl()),
    )
    ..registerLazySingleton<AliasPacksRemoteDataSource>(
      () => AliasPacksRemoteDataSourceImpl(
        firestore: FirebaseFirestore.instance,
      ),
    );
}
