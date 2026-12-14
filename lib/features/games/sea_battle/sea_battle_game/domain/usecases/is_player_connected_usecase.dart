import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/repositories/sea_battle_opponent_repository.dart';

/// Whether this player's device is connected to the game server.
/// Always true against the bot.
class IsPlayerConnectedUseCase {
  const IsPlayerConnectedUseCase(
    this._seaBattleOpponentRepository,
  );

  final SeaBattleOpponentRepository
      _seaBattleOpponentRepository;

  bool call() => _seaBattleOpponentRepository.isConnected;
}
