import 'package:bardak/core/di/di.dart';
import 'package:bardak/core/localizations/app_locale.dart';
import 'package:bardak/features/games/alias/alias_packs/domain/usecases/are_alias_packs_cached_usecase.dart';
import 'package:bardak/features/games/alias/alias_packs/domain/usecases/download_alias_packs_usecase.dart';
import 'package:bardak/features/games/alias/alias_packs/domain/usecases/get_alias_packs_usecase.dart';
import 'package:bardak/features/games/alias/alias_packs/domain/usecases/get_fallback_alias_packs_usecase.dart';
import 'package:bardak/features/games/alias/alias_packs/presentation/bloc/alias_packs_event.dart';
import 'package:bardak/features/games/alias/alias_packs/presentation/bloc/alias_packs_state.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AliasPacksBloc extends Bloc<AliasPacksEvent, AliasPacksState> {
  AliasPacksBloc({
    required this._getAliasPacksUseCase,
    required this._getFallbackAliasPacksUseCase,
    required this._areAliasPacksCachedUseCase,
    required this._downloadAliasPacksUseCase,
  }) : super(const AliasPacksInitial()) {
    on<SyncAliasPacks>(_onSyncAliasPacks, transformer: droppable());
    on<LoadAliasPacks>(_onLoadAliasPacks, transformer: restartable());
    on<DownloadAliasPacks>(_onDownloadAliasPacks, transformer: droppable());
  }

  final GetAliasPacksUseCase _getAliasPacksUseCase;
  final GetFallbackAliasPacksUseCase _getFallbackAliasPacksUseCase;
  final AreAliasPacksCachedUseCase _areAliasPacksCachedUseCase;
  final DownloadAliasPacksUseCase _downloadAliasPacksUseCase;

  Future<void> _onSyncAliasPacks(
    SyncAliasPacks event,
    Emitter<AliasPacksState> emit,
  ) async {
    for (final appLocale in AppLocale.values) {
      final locale = appLocale.locale.languageCode;

      try {
        final areCached = await _areAliasPacksCachedUseCase(locale);
        if (!areCached) await _downloadAliasPacksUseCase(locale);
      } on Exception catch (error, stackTrace) {
        logger.error(
          'Failed to sync word packs for $locale',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
  }

  Future<void> _onLoadAliasPacks(
    LoadAliasPacks event,
    Emitter<AliasPacksState> emit,
  ) async {
    try {
      final areCached = await _areAliasPacksCachedUseCase(event.locale);

      if (areCached) {
        final packs = await _getAliasPacksUseCase(event.locale);
        emit(AliasPacksLoaded(packs: packs));
      } else {
        emit(
          AliasPacksNotCached(
            fallbackPacks: _getFallbackAliasPacksUseCase(event.locale),
          ),
        );
      }
    } on Exception catch (error, stackTrace) {
      logger.error(
        'Failed to load word packs',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        AliasPacksNotCached(
          fallbackPacks: _getFallbackAliasPacksUseCase(event.locale),
        ),
      );
    }
  }

  Future<void> _onDownloadAliasPacks(
    DownloadAliasPacks event,
    Emitter<AliasPacksState> emit,
  ) async {
    try {
      await _downloadAliasPacksUseCase(event.locale);
      add(LoadAliasPacks(event.locale));
    } on Exception catch (error, stackTrace) {
      logger.error(
        'Failed to download word packs',
        error: error,
        stackTrace: stackTrace,
      );
      // A new attempt count makes this a distinct state even when the
      // fallback packs are unchanged, so the screen re-shows the notification.
      final currentState = state;
      final attempt = currentState is AliasPacksNotCached
          ? currentState.attempt + 1
          : 0;
      emit(
        AliasPacksNotCached(
          fallbackPacks: _getFallbackAliasPacksUseCase(event.locale),
          attempt: attempt,
        ),
      );
    }
  }
}
