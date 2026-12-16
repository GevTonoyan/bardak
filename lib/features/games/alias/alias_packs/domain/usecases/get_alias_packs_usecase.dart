import 'package:bardak/features/games/alias/alias_packs/domain/entities/alias_pack_entity.dart';
import 'package:bardak/features/games/alias/alias_packs/domain/repositories/alias_packs_repository.dart';

/// Gets all cached word packs for the given locale.
class GetAliasPacksUseCase {
  const GetAliasPacksUseCase(this._aliasPacksRepository);

  final AliasPacksRepository _aliasPacksRepository;

  Future<List<AliasPackEntity>> call(String localeCode) {
    return _aliasPacksRepository.getAliasPacks(localeCode);
  }
}
