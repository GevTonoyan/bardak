import 'package:bardak/features/games/alias/alias_packs/domain/entities/alias_pack_entity.dart';
import 'package:bardak/features/games/alias/alias_packs/domain/repositories/alias_packs_repository.dart';

/// Gets the bundled fallback packs shown when nothing is cached yet.
class GetFallbackAliasPacksUseCase {
  const GetFallbackAliasPacksUseCase(this._aliasPacksRepository);

  final AliasPacksRepository _aliasPacksRepository;

  List<AliasPackEntity> call(String localeCode) {
    return _aliasPacksRepository.getFallbackAliasPacks(localeCode);
  }
}
