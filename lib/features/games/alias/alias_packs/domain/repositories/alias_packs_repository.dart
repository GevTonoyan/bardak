import 'package:bardak/features/games/alias/alias_packs/domain/entities/alias_pack_entity.dart';

/// Abstract repository to handle word pack data operations.
abstract interface class AliasPacksRepository {
  /// Returns cached word packs for the given locale.
  Future<List<AliasPackEntity>> getAliasPacks(String localeCode);

  /// Returns bundled fallback packs shown when nothing is cached yet.
  List<AliasPackEntity> getFallbackAliasPacks(String localeCode);

  /// Whether word packs for the locale are cached and not stale.
  Future<bool> areAliasPacksCached(String localeCode);

  /// Downloads all word packs for the locale and caches them locally.
  Future<void> downloadAliasPacks(String localeCode);
}
