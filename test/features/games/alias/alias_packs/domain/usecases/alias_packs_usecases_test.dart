import 'package:bardak/features/games/alias/alias_packs/domain/entities/alias_pack_entity.dart';
import 'package:bardak/features/games/alias/alias_packs/domain/repositories/alias_packs_repository.dart';
import 'package:bardak/features/games/alias/alias_packs/domain/usecases/are_alias_packs_cached_usecase.dart';
import 'package:bardak/features/games/alias/alias_packs/domain/usecases/download_alias_packs_usecase.dart';
import 'package:bardak/features/games/alias/alias_packs/domain/usecases/get_alias_packs_usecase.dart';
import 'package:bardak/features/games/alias/alias_packs/domain/usecases/get_fallback_alias_packs_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAliasPacksRepository extends Mock implements AliasPacksRepository {}

const _pack = AliasPackEntity(
  id: 'animals',
  name: 'Animals',
  words: ['Cat'],
  image: '',
  imageBlurHash: '',
);

void main() {
  late _MockAliasPacksRepository repository;

  setUp(() => repository = _MockAliasPacksRepository());

  test('GetAliasPacksUseCase returns the cached packs', () async {
    when(() => repository.getAliasPacks('en')).thenAnswer((_) async => [_pack]);

    expect(await GetAliasPacksUseCase(repository)('en'), [_pack]);
  });

  test('GetFallbackAliasPacksUseCase returns the placeholders', () {
    when(() => repository.getFallbackAliasPacks('en')).thenReturn([_pack]);

    expect(GetFallbackAliasPacksUseCase(repository)('en'), [_pack]);
  });

  test('AreAliasPacksCachedUseCase queries the cache state', () async {
    when(
      () => repository.areAliasPacksCached('ru'),
    ).thenAnswer((_) async => false);

    expect(await AreAliasPacksCachedUseCase(repository)('ru'), isFalse);
  });

  test('DownloadAliasPacksUseCase downloads for the locale', () async {
    when(() => repository.downloadAliasPacks('am')).thenAnswer((_) async {});

    await DownloadAliasPacksUseCase(repository)('am');

    verify(() => repository.downloadAliasPacks('am')).called(1);
  });
}
