import 'package:bardak/features/analytics/domain/entities/events/app_events.dart';
import 'package:bardak/features/analytics/domain/entities/events/invite_events.dart';
import 'package:bardak/features/analytics/domain/entities/events/onboarding_events.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the onboarding says whether it was skipped', () {
    expect(const TutorialBeginEvent().name, 'tutorial_begin');
    expect(const TutorialBeginEvent().parameters, isEmpty);

    const complete = TutorialCompleteEvent(isSkipped: true);
    expect(complete.name, 'tutorial_complete');
    expect(complete.parameters, {'is_skipped': true});
  });

  test('a shared invite says how it was sent', () {
    const event = ShareInviteEvent(method: .copyLink);

    expect(event.name, 'share');
    expect(event.parameters, {
      'content_type': 'sea_battle_invite',
      'method': 'copy_link',
    });
    expect(
      const ShareInviteEvent(method: .shareSheet).parameters['method'],
      'share_sheet',
    );
  });

  test('joining a room names the game', () {
    expect(const JoinGroupEvent().name, 'join_group');
    expect(const JoinGroupEvent().parameters, {'game': 'sea_battle'});
  });

  test('a new Spy pack counts its words', () {
    const event = SpyPackCreatedEvent(words: 12);

    expect(event.name, 'spy_pack_created');
    expect(event.parameters, {'words': 12});
  });

  test('a theme names itself and where it was picked', () {
    const event = ThemeChangedEvent(theme: 'purple', picker: .onboarding);

    expect(event.name, 'theme_changed');
    expect(event.parameters, {'theme': 'purple', 'source': 'onboarding'});
  });

  test('ratings', () {
    const prompt = ReviewPromptRequestedEvent(game: .sudoku);
    expect(prompt.name, 'review_prompt_requested');
    expect(prompt.parameters, {'game': 'sudoku'});

    expect(const StoreListingOpenedEvent().name, 'store_listing_opened');
  });
}
