import 'package:bardak/features/games/alias/alias_packs/domain/entities/alias_pack_entity.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Remote data source for fetching word packs.
abstract interface class AliasPacksRemoteDataSource {
  /// Returns all word packs for the given locale.
  Future<List<AliasPackEntity>> getAliasPacks(String localeCode);
}

/// Implementation of [AliasPacksRemoteDataSource] backed by Firestore.
class AliasPacksRemoteDataSourceImpl implements AliasPacksRemoteDataSource {
  const AliasPacksRemoteDataSourceImpl({required this._firestore});

  // The packs' collection in Firestore, named before Alias was one game
  // of several.
  static const _aliasPacksCollection = 'word_packs';

  final FirebaseFirestore _firestore;

  @override
  Future<List<AliasPackEntity>> getAliasPacks(String localeCode) async {
    final doc = await _firestore
        .collection(_aliasPacksCollection)
        .doc(localeCode)
        .get();

    if (!doc.exists) return [];

    final data = doc.data();
    if (data == null) return [];

    return data.entries.map((entry) {
      return AliasPackEntity.fromJson(
        entry.key,
        Map<String, dynamic>.from(entry.value as Map),
      );
    }).toList();
  }
}
