import 'package:bardak/features/games/alias/alias_card_round/presentation/bloc/alias_card_round_bloc/alias_card_round_event.dart';
import 'package:bardak/features/games/alias/alias_card_round/presentation/bloc/alias_card_round_bloc/alias_card_round_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AliasCardRoundBloc
    extends Bloc<AliasCardRoundEvent, AliasCardRoundState> {
  AliasCardRoundBloc({
    required List<String> words,
    required int wordsPerCard,
    required bool soundEnabled,
  }) : super(
         AliasCardRoundState(
           words: words,
           wordsPerCard: wordsPerCard,
           soundEnabled: soundEnabled,
         ),
       ) {
    on<ToggleWord>(_onToggleWord);
    on<CompleteRound>(_onCompleteRound);
  }

  void _onToggleWord(ToggleWord event, Emitter<AliasCardRoundState> emit) {
    // A tap racing the end of the round must not emit another completed
    // state: the UI dispatches FinishRound per completed emission, and a
    // duplicate would skip the next team.
    if (state.completed) return;

    final guessed = event.isSelected
        ? {...state.guessed, event.word}
        : state.guessed.difference({event.word});

    final next = state.copyWith(guessed: guessed);

    // Deselecting a word can never complete the visible card.
    if (!event.isSelected || !next.visibleAllGuessed) {
      emit(next);
      return;
    }

    // Visible card fully guessed: show the next card, or finish the round
    // (the UI listener pops with the result).
    emit(
      next.isLastPage
          ? next.copyWith(completed: true)
          : next.copyWith(page: next.page + 1),
    );
  }

  void _onCompleteRound(
    CompleteRound event,
    Emitter<AliasCardRoundState> emit,
  ) {
    if (state.completed) return;

    emit(state.copyWith(completed: true));
  }
}
