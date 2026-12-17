import 'package:bardak/features/analytics/domain/entities/analytics_event.dart';

/// The onboarding was shown: a new player's first screen.
final class TutorialBeginEvent extends AnalyticsEvent {
  const TutorialBeginEvent();

  @override
  String get name => 'tutorial_begin';
}

/// The onboarding was left for the app, by reading it through or
/// [isSkipped] before its last page.
final class TutorialCompleteEvent extends AnalyticsEvent {
  const TutorialCompleteEvent({required this.isSkipped});

  final bool isSkipped;

  @override
  String get name => 'tutorial_complete';

  @override
  Map<String, Object> get parameters => {'is_skipped': isSkipped};
}
