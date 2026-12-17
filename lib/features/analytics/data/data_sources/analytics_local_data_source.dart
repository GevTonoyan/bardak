import 'package:shared_preferences/shared_preferences.dart';

/// What analytics remembers on this phone, in [SharedPreferences].
abstract interface class AnalyticsLocalDataSource {
  /// How many games the player has seen through, of any kind.
  int getGamesFinished();

  Future<void> updateGamesFinished(int count);
}

class AnalyticsLocalDataSourceImpl implements AnalyticsLocalDataSource {
  const AnalyticsLocalDataSourceImpl({required this._preferences});

  static const _gamesFinishedKey = 'analytics_games_finished';

  final SharedPreferences _preferences;

  @override
  int getGamesFinished() => _preferences.getInt(_gamesFinishedKey) ?? 0;

  @override
  Future<void> updateGamesFinished(int count) =>
      _preferences.setInt(_gamesFinishedKey, count);
}
