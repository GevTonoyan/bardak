import 'package:bardak/features/games/alias/alias_packs/domain/repositories/alias_packs_repository.dart';

/// Checks whether word packs for the locale are cached and not stale.
class AreAliasPacksCachedUseCase {
  const AreAliasPacksCachedUseCase(this._aliasPacksRepository);

  final AliasPacksRepository _aliasPacksRepository;

  Future<bool> call(String localeCode) =>
      _aliasPacksRepository.areAliasPacksCached(localeCode);
}
