import 'package:bardak/features/analytics/domain/entities/analytics_event.dart';
import 'package:bardak/features/analytics/domain/entities/analytics_game.dart';

/// The player made their own Spy pack, of [words] words.
final class SpyPackCreatedEvent extends AnalyticsEvent {
  const SpyPackCreatedEvent({required this.words});

  final int words;

  @override
  String get name => 'spy_pack_created';

  @override
  Map<String, Object> get parameters => {'words': words};
}

/// Where in the app a theme can be picked.
enum ThemePicker { onboarding, themes }

/// The player picked the theme named [theme], on [picker].
final class ThemeChangedEvent extends AnalyticsEvent {
  const ThemeChangedEvent({required this.theme, required this.picker});

  final String theme;
  final ThemePicker picker;

  @override
  String get name => 'theme_changed';

  @override
  Map<String, Object> get parameters => {
    'theme': theme,
    'source': picker.name,
  };
}

/// The app asked the phone to show the review prompt after a finished
/// [game]. The phone decides whether it is shown, and does not say.
final class ReviewPromptRequestedEvent extends AnalyticsEvent {
  const ReviewPromptRequestedEvent({required this.game});

  final AnalyticsGame game;

  @override
  String get name => 'review_prompt_requested';

  @override
  Map<String, Object> get parameters => {'game': game.id};
}

/// The player opened the app's store page from the settings, to rate it.
final class StoreListingOpenedEvent extends AnalyticsEvent {
  const StoreListingOpenedEvent();

  @override
  String get name => 'store_listing_opened';
}
