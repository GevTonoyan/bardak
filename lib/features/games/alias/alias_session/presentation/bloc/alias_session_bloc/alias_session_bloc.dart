import 'package:bardak/features/games/alias/alias_session/domain/entities/alias_session_entity.dart';
import 'package:bardak/features/games/alias/alias_session/domain/entities/reviewed_word.dart';
import 'package:bardak/features/games/alias/alias_session/presentation/bloc/alias_session_bloc/alias_session_event.dart';
import 'package:bardak/features/games/alias/alias_session/presentation/bloc/alias_session_bloc/alias_session_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AliasSessionBloc extends Bloc<AliasSessionEvent, AliasSessionState> {
  AliasSessionBloc({required AliasSessionEntity initialSession})
    : super(AliasSessionState(session: initialSession)) {
    on<FinishRound>(_onFinishRound);
    on<FinishAliasRoundReview>(_onFinishAliasRoundReview);
  }

  void _onFinishRound(FinishRound event, Emitter<AliasSessionState> emit) {
    final session = state.session;
    final currentTeamIndex = session.currentTeamIndex;

    final teams = [...session.teams];
    teams[currentTeamIndex] = teams[currentTeamIndex].withRoundScore(
      event.reviewedWords.totalScore,
    );

    final allTeamsPlayedRound = currentTeamIndex + 1 >= teams.length;

    final (nextTeamIndex, nextRoundIndex) = switch (allTeamsPlayedRound) {
      true => (0, session.currentRoundIndex + 1),
      false => (currentTeamIndex + 1, session.currentRoundIndex),
    };

    final updated = session.copyWith(
      teams: teams,
      remainingWords: session.remainingWords
          .skip(event.reviewedWords.length)
          .toList(),
      currentRoundIndex: nextRoundIndex,
      currentTeamIndex: nextTeamIndex,
      previousTeamIndex: currentTeamIndex,
      pendingReviewWords: event.reviewedWords,
    );

    final winningTeamIndex = allTeamsPlayedRound
        ? updated.findWinningTeamIndex()
        : null;

    emit(
      AliasSessionState(
        session: updated.copyWith(
          isGameFinished: winningTeamIndex != null,
          winningTeamIndex: winningTeamIndex,
        ),
      ),
    );
  }

  void _onFinishAliasRoundReview(
    FinishAliasRoundReview event,
    Emitter<AliasSessionState> emit,
  ) {
    final session = state.session;
    final lastPlayedTeamIndex = session.previousTeamIndex;

    final teams = [...session.teams];
    teams[lastPlayedTeamIndex] = teams[lastPlayedTeamIndex].withLastRoundScore(
      event.reviewedWords.totalScore,
    );

    emit(
      AliasSessionState(
        session: session.copyWith(
          teams: teams,
          pendingReviewWords: event.reviewedWords,
        ),
      ),
    );
  }
}
