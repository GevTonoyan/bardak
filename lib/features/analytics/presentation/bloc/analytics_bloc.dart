import 'package:bardak/features/analytics/domain/usecases/log_analytics_event_usecase.dart';
import 'package:bardak/features/analytics/domain/usecases/log_game_end_usecase.dart';
import 'package:bardak/features/analytics/presentation/bloc/analytics_event.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// How screens send analytics. App-wide and holding no state: it only
/// hands each event to its use case.
///
/// A BLoC that logs takes [LogAnalyticsEventUseCase] itself, not this.
class AnalyticsBloc extends Bloc<AnalyticsBlocEvent, void> {
  AnalyticsBloc({
    required this._logAnalyticsEventUseCase,
    required this._logGameEndUseCase,
  }) : super(null) {
    on<LogAnalytics>(_onLogAnalytics, transformer: sequential());
    on<LogGameEnd>(_onLogGameEnd, transformer: sequential());
  }

  final LogAnalyticsEventUseCase _logAnalyticsEventUseCase;
  final LogGameEndUseCase _logGameEndUseCase;

  Future<void> _onLogAnalytics(
    LogAnalytics event,
    Emitter<void> emit,
  ) => _logAnalyticsEventUseCase(event.event);

  Future<void> _onLogGameEnd(
    LogGameEnd event,
    Emitter<void> emit,
  ) => _logGameEndUseCase(event.event);
}
