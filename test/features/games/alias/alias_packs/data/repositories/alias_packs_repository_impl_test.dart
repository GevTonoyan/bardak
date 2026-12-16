import 'package:bardak/features/games/alias/alias_packs/data/data_sources/alias_packs_local_data_source.dart';
import 'package:bardak/features/games/alias/alias_packs/data/data_sources/alias_packs_remote_data_source.dart';
import 'package:bardak/features/games/alias/alias_packs/data/repositories/alias_packs_repository_impl.dart';
import 'package:bardak/features/games/alias/alias_packs/domain/entities/alias_pack_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockLocalDataSource extends Mock implements AliasPacksLocalDataSource {}

class _MockRemoteDataSource extends Mock
    implements AliasPacksRemoteDataSource {}

const _pack = AliasPackEntity(
  id: 'animals',
  name: 'Animals',
  words: ['Cat'],
  image: '',
  imageBlurHash: '',
);

void main() {
  late _MockLocalDataSource local;
  late _MockRemoteDataSource remote;
  late AliasPacksRepositoryImpl repository;

  setUp(() {
    local = _MockLocalDataSource();
    remote = _MockRemoteDataSource();
    repository = AliasPacksRepositoryImpl(
      localDataSource: local,
      remoteDataSource: remote,
    );
  });

  group('areAliasPacksCached', () {
    test('true only when cached and the sync window is fresh', () async {
      when(() => local.areAliasPacksCached('en')).thenAnswer((_) async => true);
      when(local.isSyncNeeded).thenReturn(false);

      expect(await repository.areAliasPacksCached('en'), isTrue);
    });

    test('false when the cache is stale', () async {
      when(() => local.areAliasPacksCached('en')).thenAnswer((_) async => true);
      when(local.isSyncNeeded).thenReturn(true);

      expect(await repository.areAliasPacksCached('en'), isFalse);
    });

    test('false when nothing is cached', () async {
      when(() => local.areAliasPacksCached('en'))
          .thenAnswer((_) async => false);
      when(local.isSyncNeeded).thenReturn(false);

      expect(await repository.areAliasPacksCached('en'), isFalse);
    });
  });

  group('downloadAliasPacks', () {
    test('caches the remote packs and stamps the sync time', () async {
      when(
        () => remote.getAliasPacks('en'),
      ).thenAnswer((_) async => const [_pack]);
      when(
        () => local.cacheAliasPacks('en', const [_pack]),
      ).thenAnswer((_) async {});
      when(local.updateLastSyncTimestamp).thenAnswer((_) async {});

      await repository.downloadAliasPacks('en');

      verifyInOrder([
        () => remote.getAliasPacks('en'),
        () => local.cacheAliasPacks('en', const [_pack]),
        local.updateLastSyncTimestamp,
      ]);
    });
  });

  test('getAliasPacks and fallbacks delegate to the local source', () async {
    when(() => local.getAliasPacks('en'))
        .thenAnswer((_) async => const [_pack]);
    when(() => local.getFallbackAliasPacks('en')).thenReturn(const [_pack]);

    expect(await repository.getAliasPacks('en'), const [_pack]);
    expect(repository.getFallbackAliasPacks('en'), const [_pack]);
    verifyNever(() => remote.getAliasPacks(any()));
  });
}
