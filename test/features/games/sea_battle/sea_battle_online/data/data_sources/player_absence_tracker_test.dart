import 'package:bardak/features/games/sea_battle/sea_battle_online/data/data_sources/player_absence_tracker.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const period = Duration(seconds: 30);
  late DateTime now;
  late PlayerAbsenceTracker tracker;

  void wait(int seconds) => now = now.add(Duration(seconds: seconds));

  setUp(() {
    now = DateTime(2026);
    tracker = PlayerAbsenceTracker(now: () => now);
  });

  test('a player never away has been present', () {
    expect(tracker.hasBeenPresentFor(period), isTrue);
  });

  test('a player away now is not present', () {
    tracker.markAway(.offline);
    wait(60);

    expect(tracker.hasBeenPresentFor(period), isFalse);
  });

  test('a player back only lately has not been present long enough', () {
    tracker.markAway(.background);
    wait(60);
    tracker.markBack(.background);
    wait(10);

    expect(tracker.hasBeenPresentFor(period), isFalse);

    wait(20);
    expect(tracker.hasBeenPresentFor(period), isTrue);
  });

  test('a player stays away while any absence lasts', () {
    tracker
      ..markAway(.background)
      ..markAway(.offline)
      ..markBack(.background);
    wait(60);

    expect(tracker.hasBeenPresentFor(period), isFalse);

    tracker.markBack(.offline);
    wait(30);
    expect(tracker.hasBeenPresentFor(period), isTrue);
  });

  test('coming back from an absence that never began changes nothing', () {
    tracker.markBack(.offline);

    expect(tracker.hasBeenPresentFor(period), isTrue);
  });
}
