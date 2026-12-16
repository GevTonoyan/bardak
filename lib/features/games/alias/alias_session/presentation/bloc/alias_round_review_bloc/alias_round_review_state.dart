import 'package:bardak/features/games/alias/alias_session/domain/entities/reviewed_word.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/entities/alias_mode.dart';
import 'package:equatable/equatable.dart';

class AliasRoundReviewState extends Equatable {
  const AliasRoundReviewState({
    required this.reviewedWords,
    required this.aliasMode,
    required this.wordsPerCard,
  });

  final List<ReviewedWord> reviewedWords;
  final AliasMode aliasMode;
  final int wordsPerCard;

  int get guessedCount => reviewedWords.where((e) => e.status.isGuessed).length;

  Map<int, List<ReviewedWord>> get pagedReviewedWords {
    if (reviewedWords.isEmpty) return const <int, List<ReviewedWord>>{};
    final pages = <int, List<ReviewedWord>>{};
    for (
      var start = 0, page = 0;
      start < reviewedWords.length;
      start += wordsPerCard, page++
    ) {
      final end = (start + wordsPerCard) > reviewedWords.length
          ? reviewedWords.length
          : (start + wordsPerCard);
      pages[page] = reviewedWords.sublist(start, end);
    }
    return pages;
  }

  /// Guessed words per page index, for card review UI.
  Map<int, Set<String>> get guessedByPage {
    final paged = pagedReviewedWords;
    return {
      for (final entry in paged.entries)
        entry.key: entry.value
            .where((e) => e.status.isGuessed)
            .map((e) => e.word)
            .toSet(),
    };
  }

  AliasRoundReviewState copyWith({List<ReviewedWord>? reviewedWords}) {
    return AliasRoundReviewState(
      reviewedWords: reviewedWords ?? this.reviewedWords,
      aliasMode: aliasMode,
      wordsPerCard: wordsPerCard,
    );
  }

  @override
  List<Object?> get props => [reviewedWords, aliasMode, wordsPerCard];
}
