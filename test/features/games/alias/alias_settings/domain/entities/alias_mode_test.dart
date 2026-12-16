import 'package:bardak/features/games/alias/alias_settings/domain/entities/alias_mode.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AliasMode.fromString', () {
    test('parses persisted names', () {
      expect(AliasMode.fromString('card'), AliasMode.card);
      expect(AliasMode.fromString('singleWord'), AliasMode.singleWord);
    });

    test('defaults to card for null or unknown values', () {
      expect(AliasMode.fromString(null), AliasMode.card);
      expect(AliasMode.fromString('garbage'), AliasMode.card);
      expect(AliasMode.fromString(''), AliasMode.card);
    });
  });
}
