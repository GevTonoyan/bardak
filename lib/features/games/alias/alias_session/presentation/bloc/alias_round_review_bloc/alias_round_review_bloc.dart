import 'package:bardak/features/games/alias/alias_session/domain/entities/reviewed_word.dart';
import 'package:bardak/features/games/alias/alias_session/presentation/bloc/alias_round_review_bloc/alias_round_review_event.dart';
import 'package:bardak/features/games/alias/alias_session/presentation/bloc/alias_round_review_bloc/alias_round_review_state.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/entities/alias_mode.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AliasRoundReviewBloc
    extends Bloc<AliasRoundReviewEvent, AliasRoundReviewState> {
  AliasRoundReviewBloc({
    required List<ReviewedWord> words,
    required AliasMode aliasMode,
    required int wordsPerCard,
  }) : super(
         AliasRoundReviewState(
           reviewedWords: List<ReviewedWord>.from(words),
           aliasMode: aliasMode,
           wordsPerCard: wordsPerCard,
         ),
       ) {
    on<ToggleWord>(_onToggleWord);
    on<UpdateGuessedWords>(_onUpdateGuessedWords);
  }

  void _onToggleWord(ToggleWord event, Emitter<AliasRoundReviewState> emit) {
    final index = event.index;
    final words = state.reviewedWords;
    if (index < 0 || index >= words.length) return;

    final updated = List<ReviewedWord>.from(words);
    final item = updated[index];
    updated[index] = (
      word: item.word,
      status: _toggleStatus(current: item.status, index: index),
    );
    emit(state.copyWith(reviewedWords: updated));
  }

  WordReviewStatus _toggleStatus({
    required WordReviewStatus current,
    required int index,
  }) {
    final isLastWord = index == state.reviewedWords.length - 1;

    return switch (current) {
      WordReviewStatus.guessed =>
        (state.aliasMode == AliasMode.singleWord && !isLastWord)
            ? WordReviewStatus.skipped
            : WordReviewStatus.notGuessed,

      _ => WordReviewStatus.guessed,
    };
  }

  void _onUpdateGuessedWords(
    UpdateGuessedWords event,
    Emitter<AliasRoundReviewState> emit,
  ) {
    final guessedSet = event.guessedWords;
    final updated = state.reviewedWords
        .map(
          (e) => (
            word: e.word,
            status: guessedSet.contains(e.word)
                ? WordReviewStatus.guessed
                : WordReviewStatus.notGuessed,
          ),
        )
        .toList();
    emit(state.copyWith(reviewedWords: updated));
  }
}
