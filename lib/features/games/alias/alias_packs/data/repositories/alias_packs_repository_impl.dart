import 'package:bardak/features/games/alias/alias_packs/data/data_sources/alias_packs_local_data_source.dart';
import 'package:bardak/features/games/alias/alias_packs/data/data_sources/alias_packs_remote_data_source.dart';
import 'package:bardak/features/games/alias/alias_packs/domain/entities/alias_pack_entity.dart';
import 'package:bardak/features/games/alias/alias_packs/domain/repositories/alias_packs_repository.dart';

/// Implementation of the [AliasPacksRepository] interface.
class AliasPacksRepositoryImpl implements AliasPacksRepository {
  const AliasPacksRepositoryImpl({
    required this._localDataSource,
    required this._remoteDataSource,
  });

  final AliasPacksLocalDataSource _localDataSource;
  final AliasPacksRemoteDataSource _remoteDataSource;

  @override
  Future<List<AliasPackEntity>> getAliasPacks(String localeCode) {
    return _localDataSource.getAliasPacks(localeCode);
  }

  @override
  List<AliasPackEntity> getFallbackAliasPacks(String localeCode) {
    return _localDataSource.getFallbackAliasPacks(localeCode);
  }

  @override
  Future<bool> areAliasPacksCached(String localeCode) async {
    final isCached = await _localDataSource.areAliasPacksCached(localeCode);
    return isCached && !_localDataSource.isSyncNeeded();
  }

  @override
  Future<void> downloadAliasPacks(String localeCode) async {
    final packs = await _remoteDataSource.getAliasPacks(localeCode);
    await _localDataSource.cacheAliasPacks(localeCode, packs);
    await _localDataSource.updateLastSyncTimestamp();
  }
}
