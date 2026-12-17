import 'package:equatable/equatable.dart';

/// Something that happened in the app, counted in analytics.
///
/// Every event is a subclass, so all the app ever sends is listed in code
/// and a typo in a name or parameter cannot split one event into two.
///
/// Names and parameter keys are snake_case, start with a letter and are at
/// most 40 characters long; an event has at most 25 parameters. Parameter
/// values are a [String] (at most 100 characters), a [num] or a [bool].
abstract class AnalyticsEvent extends Equatable {
  const AnalyticsEvent();

  /// What happened, such as `game_finished`.
  String get name;

  /// The details analytics can split it by.
  Map<String, Object> get parameters => const {};

  @override
  List<Object?> get props => [name, parameters];
}
