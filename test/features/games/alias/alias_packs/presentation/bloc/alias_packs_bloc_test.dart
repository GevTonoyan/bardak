import 'package:bardak/core/di/di.dart';
import 'package:bardak/core/logging/app_logger.dart';
import 'package:bardak/core/logging/console_logger.dart';
import 'package:bardak/features/games/alias/alias_packs/domain/entities/alias_pack_entity.dart';
import 'package:bardak/features/games/alias/alias_packs/domain/usecases/are_alias_packs_cached_usecase.dart';
import 'package:bardak/features/games/alias/alias_packs/domain/usecases/download_alias_packs_usecase.dart';
import 'package:bardak/features/games/alias/alias_packs/domain/usecases/get_alias_packs_usecase.dart';
import 'package:bardak/features/games/alias/alias_packs/domain/usecases/get_fallback_alias_packs_usecase.dart';
import 'package:bardak/features/games/alias/alias_packs/presentation/bloc/alias_packs_bloc.dart';
import 'package:bardak/features/games/alias/alias_packs/presentation/bloc/alias_packs_event.dart';
import 'package:bardak/features/games/alias/alias_packs/presentation/bloc/alias_packs_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetAliasPacks extends Mock implements GetAliasPacksUseCase {}

class _MockGetFallbackAliasPacks extends Mock
    implements GetFallbackAliasPacksUseCase {}

class _MockAreAliasPacksCached extends Mock
    implements AreAliasPacksCachedUseCase {}

class _MockDownloadAliasPacks extends Mock
    implements DownloadAliasPacksUseCase {}

const _pack = AliasPackEntity(
  id: 'animals',
  name: 'Animals',
  words: ['Cat'],
  image: 'url',
  imageBlurHash: 'hash',
);

const _fallback = AliasPackEntity(
  id: 'animals',
  name: 'Animals',
  words: [],
  image: '',
  imageBlurHash: 'hash',
);

void main() {
  late _MockGetAliasPacks getAliasPacks;
  late _MockGetFallbackAliasPacks getFallbackAliasPacks;
  late _MockAreAliasPacksCached areAliasPacksCached;
  late _MockDownloadAliasPacks downloadAliasPacks;

  setUpAll(() {
    if (!sl.isRegistered<AppLogger>()) {
      sl.registerLazySingleton<AppLogger>(ConsoleLogger.new);
    }
  });

  setUp(() {
    getAliasPacks = _MockGetAliasPacks();
    getFallbackAliasPacks = _MockGetFallbackAliasPacks();
    areAliasPacksCached = _MockAreAliasPacksCached();
    downloadAliasPacks = _MockDownloadAliasPacks();
  });

  AliasPacksBloc buildBloc() => AliasPacksBloc(
    getAliasPacksUseCase: getAliasPacks,
    getFallbackAliasPacksUseCase: getFallbackAliasPacks,
    areAliasPacksCachedUseCase: areAliasPacksCached,
    downloadAliasPacksUseCase: downloadAliasPacks,
  );

  group('LoadAliasPacks', () {
    test('emits the cached packs when the cache is fresh', () async {
      when(() => areAliasPacksCached('en')).thenAnswer((_) async => true);
      when(() => getAliasPacks('en')).thenAnswer((_) async => [_pack]);

      final bloc = buildBloc()..add(const LoadAliasPacks('en'));
      addTearDown(bloc.close);
      await pumpEventQueue();

      expect(bloc.state, const AliasPacksLoaded(packs: [_pack]));
    });

    test('emits fallback placeholders when nothing is cached', () async {
      when(() => areAliasPacksCached('en')).thenAnswer((_) async => false);
      when(() => getFallbackAliasPacks('en')).thenReturn([_fallback]);

      final bloc = buildBloc()..add(const LoadAliasPacks('en'));
      addTearDown(bloc.close);
      await pumpEventQueue();

      expect(bloc.state, const AliasPacksNotCached(fallbackPacks: [_fallback]));
      verifyNever(() => getAliasPacks(any()));
    });

    test('falls back to placeholders when loading fails', () async {
      when(() => areAliasPacksCached('en')).thenThrow(Exception('io'));
      when(() => getFallbackAliasPacks('en')).thenReturn([_fallback]);

      final bloc = buildBloc()..add(const LoadAliasPacks('en'));
      addTearDown(bloc.close);
      await pumpEventQueue();

      expect(bloc.state, const AliasPacksNotCached(fallbackPacks: [_fallback]));
    });
  });

  group('DownloadAliasPacks', () {
    test('downloads then reloads the packs', () async {
      when(() => downloadAliasPacks('en')).thenAnswer((_) async {});
      when(() => areAliasPacksCached('en')).thenAnswer((_) async => true);
      when(() => getAliasPacks('en')).thenAnswer((_) async => [_pack]);

      final bloc = buildBloc()..add(const DownloadAliasPacks('en'));
      addTearDown(bloc.close);
      await pumpEventQueue();

      verify(() => downloadAliasPacks('en')).called(1);
      expect(bloc.state, const AliasPacksLoaded(packs: [_pack]));
    });

    test('shows placeholders when the download fails', () async {
      when(() => downloadAliasPacks('en')).thenThrow(Exception('offline'));
      when(() => getFallbackAliasPacks('en')).thenReturn([_fallback]);

      final bloc = buildBloc()..add(const DownloadAliasPacks('en'));
      addTearDown(bloc.close);
      await pumpEventQueue();

      expect(bloc.state, const AliasPacksNotCached(fallbackPacks: [_fallback]));
    });

    test('a repeated failed download re-emits a distinct state', () async {
      when(() => downloadAliasPacks('en')).thenThrow(Exception('offline'));
      when(() => getFallbackAliasPacks('en')).thenReturn([_fallback]);

      final bloc = buildBloc();
      addTearDown(bloc.close);

      final states = <AliasPacksState>[];
      final sub = bloc.stream.listen(states.add);

      bloc.add(const DownloadAliasPacks('en'));
      await pumpEventQueue();
      bloc.add(const DownloadAliasPacks('en'));
      await pumpEventQueue();
      await sub.cancel();

      // Two failures emit two distinct states (bumped attempt), so the
      // screen's listener fires again and re-shows the notification.
      expect(states.length, 2);
      expect(states.first, isNot(states.last));
    });
  });

  group('SyncAliasPacks', () {
    test('downloads only locales that are not cached', () async {
      when(() => areAliasPacksCached('en')).thenAnswer((_) async => true);
      when(() => areAliasPacksCached('ru')).thenAnswer((_) async => false);
      when(() => areAliasPacksCached('am')).thenAnswer((_) async => false);
      when(() => downloadAliasPacks(any())).thenAnswer((_) async {});

      final bloc = buildBloc()..add(const SyncAliasPacks());
      addTearDown(bloc.close);
      await pumpEventQueue();

      verifyNever(() => downloadAliasPacks('en'));
      verify(() => downloadAliasPacks('ru')).called(1);
      verify(() => downloadAliasPacks('am')).called(1);
    });

    test('one failing locale does not stop the others', () async {
      when(() => areAliasPacksCached(any())).thenAnswer((_) async => false);
      when(() => downloadAliasPacks('en')).thenThrow(Exception('offline'));
      when(() => downloadAliasPacks('ru')).thenAnswer((_) async {});
      when(() => downloadAliasPacks('am')).thenAnswer((_) async {});

      final bloc = buildBloc()..add(const SyncAliasPacks());
      addTearDown(bloc.close);
      await pumpEventQueue();

      verify(() => downloadAliasPacks('ru')).called(1);
      verify(() => downloadAliasPacks('am')).called(1);
    });
  });
}
