import 'package:bardak/features/games/alias/alias_settings/domain/entities/alias_mode.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/entities/alias_settings_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AliasSettingsEntity defaults', () {
    test('match the documented game defaults', () {
      const settings = AliasSettingsEntity();

      expect(settings.aliasMode, AliasMode.card);
      expect(settings.roundDuration, 60);
      expect(settings.pointsToWin, 60);
      expect(settings.allowSkipping, isTrue);
      expect(settings.wordsPerCard, 6);
    });
  });

  group('round duration bounds', () {
    test('can move within (30, 120)', () {
      const settings = AliasSettingsEntity();

      expect(settings.canDecreaseRoundDuration, isTrue);
      expect(settings.canIncreaseRoundDuration, isTrue);
    });

    test('cannot decrease below 30', () {
      const settings = AliasSettingsEntity(roundDuration: 30);

      expect(settings.canDecreaseRoundDuration, isFalse);
      expect(settings.canIncreaseRoundDuration, isTrue);
    });

    test('cannot increase above 120', () {
      const settings = AliasSettingsEntity(roundDuration: 120);

      expect(settings.canIncreaseRoundDuration, isFalse);
      expect(settings.canDecreaseRoundDuration, isTrue);
    });
  });

  group('points to win bounds', () {
    test('cannot decrease below 30', () {
      const settings = AliasSettingsEntity(pointsToWin: 30);

      expect(settings.canDecreasePointsToWin, isFalse);
      expect(settings.canIncreasePointsToWin, isTrue);
    });

    test('cannot increase above 120', () {
      const settings = AliasSettingsEntity(pointsToWin: 120);

      expect(settings.canIncreasePointsToWin, isFalse);
      expect(settings.canDecreasePointsToWin, isTrue);
    });
  });

  group('copyWith', () {
    test('replaces only the given fields', () {
      const settings = AliasSettingsEntity();

      final updated = settings.copyWith(
        aliasMode: AliasMode.singleWord,
        allowSkipping: false,
      );

      expect(updated.aliasMode, AliasMode.singleWord);
      expect(updated.allowSkipping, isFalse);
      expect(updated.roundDuration, settings.roundDuration);
      expect(updated.pointsToWin, settings.pointsToWin);
      expect(updated.wordsPerCard, settings.wordsPerCard);
    });
  });
}
