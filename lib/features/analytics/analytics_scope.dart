import 'package:bardak/core/di/di.dart';
import 'package:bardak/features/analytics/data/data_sources/analytics_local_data_source.dart';
import 'package:bardak/features/analytics/data/data_sources/analytics_remote_data_source.dart';
import 'package:bardak/features/analytics/data/repositories/analytics_repository_impl.dart';
import 'package:bardak/features/analytics/domain/repositories/analytics_repository.dart';
import 'package:bardak/features/analytics/domain/usecases/log_analytics_event_usecase.dart';
import 'package:bardak/features/analytics/domain/usecases/log_game_end_usecase.dart';
import 'package:bardak/features/analytics/domain/usecases/log_screen_view_usecase.dart';
import 'package:bardak/features/analytics/domain/usecases/update_analytics_app_language_usecase.dart';
import 'package:bardak/features/analytics/domain/usecases/update_analytics_enabled_usecase.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

void injectAnalyticsScope() {
  if (sl.isRegistered<AnalyticsRepository>()) return;

  sl
    ..registerLazySingleton<LogAnalyticsEventUseCase>(
      () => LogAnalyticsEventUseCase(sl()),
    )
    ..registerLazySingleton<LogGameEndUseCase>(
      () => LogGameEndUseCase(sl()),
    )
    ..registerLazySingleton<LogScreenViewUseCase>(
      () => LogScreenViewUseCase(sl()),
    )
    ..registerLazySingleton<UpdateAnalyticsEnabledUseCase>(
      () => UpdateAnalyticsEnabledUseCase(sl()),
    )
    ..registerLazySingleton<UpdateAnalyticsAppLanguageUseCase>(
      () => UpdateAnalyticsAppLanguageUseCase(sl()),
    )
    ..registerLazySingleton<AnalyticsRepository>(
      () => AnalyticsRepositoryImpl(
        remoteDataSource: sl(),
        localDataSource: sl(),
      ),
    )
    ..registerLazySingleton<AnalyticsLocalDataSource>(
      () => AnalyticsLocalDataSourceImpl(preferences: sl()),
    )
    // Lazy: Firebase is initialized only after the scopes are injected.
    ..registerLazySingleton<AnalyticsRemoteDataSource>(
      () => AnalyticsRemoteDataSourceImpl(
        analytics: FirebaseAnalytics.instance,
      ),
    );
}
