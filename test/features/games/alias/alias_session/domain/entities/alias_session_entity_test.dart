import 'package:bardak/features/games/alias/alias_session/domain/entities/alias_session_entity.dart';
import 'package:bardak/features/games/alias/alias_session/domain/entities/alias_team_entity.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/entities/alias_mode.dart';
import 'package:flutter_test/flutter_test.dart';

AliasSessionEntity _session({
  required List<AliasTeamEntity> teams,
  int pointsToWin = 60,
}) {
  return AliasSessionEntity(
    aliasMode: AliasMode.card,
    teams: teams,
    roundDuration: 60,
    pointsToWin: pointsToWin,
    soundEnabled: false,
    wordsPerCard: 6,
    allowSkipping: true,
    remainingWords: const ['w1', 'w2'],
  );
}

void main() {
  group('AliasSessionEntity.findWinningTeamIndex', () {
    test('returns null while nobody reached pointsToWin', () {
      final session = _session(
        teams: const [
          AliasTeamEntity(name: 'A', roundScores: [30]),
          AliasTeamEntity(name: 'B', roundScores: [59]),
        ],
      );

      expect(session.findWinningTeamIndex(), isNull);
    });

    test('returns the single qualified team', () {
      final session = _session(
        teams: const [
          AliasTeamEntity(name: 'A', roundScores: [30]),
          AliasTeamEntity(name: 'B', roundScores: [60]),
          AliasTeamEntity(name: 'C', roundScores: [10]),
        ],
      );

      expect(session.findWinningTeamIndex(), 1);
    });

    test('returns the leader when several teams qualified', () {
      final session = _session(
        teams: const [
          AliasTeamEntity(name: 'A', roundScores: [61]),
          AliasTeamEntity(name: 'B', roundScores: [70]),
          AliasTeamEntity(name: 'C', roundScores: [59]),
        ],
      );

      expect(session.findWinningTeamIndex(), 1);
    });

    test('returns null on a tie at the top so play continues', () {
      final session = _session(
        teams: const [
          AliasTeamEntity(name: 'A', roundScores: [65]),
          AliasTeamEntity(name: 'B', roundScores: [65]),
        ],
      );

      expect(session.findWinningTeamIndex(), isNull);
    });

    test('reaching exactly pointsToWin qualifies', () {
      final session = _session(
        teams: const [
          AliasTeamEntity(name: 'A', roundScores: [60]),
          AliasTeamEntity(name: 'B', roundScores: [0]),
        ],
      );

      expect(session.findWinningTeamIndex(), 0);
    });
  });

  group('AliasSessionEntity.copyWith', () {
    test('replaces only the given fields', () {
      final session = _session(
        teams: const [AliasTeamEntity(name: 'A')],
      );

      final updated = session.copyWith(
        currentTeamIndex: 2,
        currentRoundIndex: 1,
      );

      expect(updated.currentTeamIndex, 2);
      expect(updated.currentRoundIndex, 1);
      expect(updated.previousTeamIndex, session.previousTeamIndex);
      expect(updated.teams, session.teams);
      expect(updated.pointsToWin, session.pointsToWin);
    });
  });
}
