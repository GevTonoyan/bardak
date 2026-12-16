import 'package:bardak/features/games/alias/alias_packs/domain/repositories/alias_packs_repository.dart';

/// Downloads all word packs for the locale and caches them locally.
class DownloadAliasPacksUseCase {
  const DownloadAliasPacksUseCase(this._aliasPacksRepository);

  final AliasPacksRepository _aliasPacksRepository;

  Future<void> call(String localeCode) =>
      _aliasPacksRepository.downloadAliasPacks(localeCode);
}
