import 'package:bardak/features/analytics/domain/entities/analytics_event.dart';
import 'package:bardak/features/analytics/domain/entities/events/game_events.dart';
import 'package:equatable/equatable.dart';

/// Base class for all events sent to the analytics BLoC.
///
/// Not `AnalyticsEvent`: that name belongs to what is sent to analytics.
sealed class AnalyticsBlocEvent extends Equatable {
  const AnalyticsBlocEvent();
}

/// Sends [event] to analytics.
class LogAnalytics extends AnalyticsBlocEvent {
  const LogAnalytics(this.event);

  final AnalyticsEvent event;

  @override
  List<Object?> get props => [event];
}

/// Sends that a game came to its end, which also counts the player's
/// finished games.
class LogGameEnd extends AnalyticsBlocEvent {
  const LogGameEnd(this.event);

  final GameEndEvent event;

  @override
  List<Object?> get props => [event];
}
