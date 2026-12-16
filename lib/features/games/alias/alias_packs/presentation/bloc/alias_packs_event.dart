import 'package:equatable/equatable.dart';

sealed class AliasPacksEvent extends Equatable {
  const AliasPacksEvent();

  @override
  List<Object?> get props => [];
}

/// Loads the word packs for the given locale from the local cache.
class LoadAliasPacks extends AliasPacksEvent {
  const LoadAliasPacks(this.locale);

  final String locale;

  @override
  List<Object?> get props => [locale];
}

/// Downloads word packs for every supported locale that is missing or stale.
class SyncAliasPacks extends AliasPacksEvent {
  const SyncAliasPacks();
}

/// Downloads the word packs for the given locale, then reloads them.
class DownloadAliasPacks extends AliasPacksEvent {
  const DownloadAliasPacks(this.locale);

  final String locale;

  @override
  List<Object?> get props => [locale];
}
