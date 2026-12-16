import 'package:bardak/features/games/alias/alias_session/domain/entities/reviewed_word.dart';
import 'package:equatable/equatable.dart';

sealed class AliasSessionEvent extends Equatable {
  const AliasSessionEvent();

  @override
  List<Object?> get props => [];
}

/// Records the finished round: scores it and advances to the next team.
class FinishRound extends AliasSessionEvent {
  const FinishRound({required this.reviewedWords});

  final List<ReviewedWord> reviewedWords;

  @override
  List<Object?> get props => [reviewedWords];
}

/// Applies review corrections to the last played round's score.
class FinishAliasRoundReview extends AliasSessionEvent {
  const FinishAliasRoundReview({required this.reviewedWords});

  final List<ReviewedWord> reviewedWords;

  @override
  List<Object?> get props => [reviewedWords];
}
