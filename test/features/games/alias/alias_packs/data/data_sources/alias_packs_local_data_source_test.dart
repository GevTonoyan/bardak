import 'dart:io';

import 'package:bardak/features/games/alias/alias_packs/data/data_sources/alias_packs_local_data_source.dart';
import 'package:bardak/features/games/alias/alias_packs/domain/entities/alias_pack_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _pack = AliasPackEntity(
  id: 'animals',
  name: 'Animals',
  words: ['Cat', 'Dog'],
  easyWords: ['Cat'],
  image: 'url',
  imageBlurHash: 'hash',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory hiveDir;
  late AliasPacksLocalDataSourceImpl dataSource;

  setUp(() async {
    hiveDir = Directory.systemTemp.createTempSync('word_packs_test');
    Hive.init(hiveDir.path);
    SharedPreferences.setMockInitialValues(const {});
    dataSource = AliasPacksLocalDataSourceImpl(
      preferences: await SharedPreferences.getInstance(),
    );
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    await Hive.close();
    hiveDir.deleteSync(recursive: true);
  });

  group('pack cache', () {
    test('nothing is cached initially', () async {
      expect(await dataSource.areAliasPacksCached('en'), isFalse);
    });

    test('cached packs round-trip', () async {
      await dataSource.cacheAliasPacks('en', const [_pack]);

      expect(await dataSource.areAliasPacksCached('en'), isTrue);
      expect(await dataSource.getAliasPacks('en'), const [_pack]);
    });

    test('caching replaces the previous packs entirely', () async {
      await dataSource.cacheAliasPacks('en', const [_pack]);

      const replacement = AliasPackEntity(
        id: 'food',
        name: 'Food',
        words: ['Pizza'],
        image: '',
        imageBlurHash: '',
      );
      await dataSource.cacheAliasPacks('en', const [replacement]);

      expect(await dataSource.getAliasPacks('en'), const [replacement]);
    });

    test('locales are cached independently', () async {
      await dataSource.cacheAliasPacks('en', const [_pack]);

      expect(await dataSource.areAliasPacksCached('ru'), isFalse);
    });
  });

  group('sync window', () {
    test('sync is needed before the first sync', () {
      expect(dataSource.isSyncNeeded(), isTrue);
    });

    test('sync is not needed right after a sync', () async {
      await dataSource.updateLastSyncTimestamp();

      expect(dataSource.isSyncNeeded(), isFalse);
    });
  });

  test('fallback packs carry a blur hash but no words', () {
    final fallbacks = dataSource.getFallbackAliasPacks('en');

    expect(fallbacks, isNotEmpty);
    for (final pack in fallbacks) {
      expect(pack.imageBlurHash, isNotEmpty);
      expect(pack.words, isEmpty);
    }
  });
}
