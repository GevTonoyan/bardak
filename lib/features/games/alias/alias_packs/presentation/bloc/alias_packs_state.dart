import 'package:bardak/features/games/alias/alias_packs/domain/entities/alias_pack_entity.dart';
import 'package:equatable/equatable.dart';

sealed class AliasPacksState extends Equatable {
  const AliasPacksState();

  @override
  List<Object?> get props => [];
}

/// Initial state before any packs are loaded.
class AliasPacksInitial extends AliasPacksState {
  const AliasPacksInitial();
}

/// State when word packs are successfully loaded from the cache.
class AliasPacksLoaded extends AliasPacksState {
  const AliasPacksLoaded({required this.packs});

  final List<AliasPackEntity> packs;

  @override
  List<Object?> get props => [packs];
}

/// State when nothing is cached; shows fallback packs that need a download.
class AliasPacksNotCached extends AliasPacksState {
  const AliasPacksNotCached({
    required this.fallbackPacks,
    this.attempt = 0,
  });

  final List<AliasPackEntity> fallbackPacks;

  /// Bumped on each failed download so a repeated failure is a *distinct*
  /// state, letting the UI re-show the "no connection" notification (an
  /// identical state would be suppressed by the bloc and show nothing).
  final int attempt;

  @override
  List<Object?> get props => [fallbackPacks, attempt];
}
