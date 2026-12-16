import 'package:bardak/features/games/alias/alias_session/domain/entities/alias_session_entity.dart';
import 'package:equatable/equatable.dart';

class AliasSessionState extends Equatable {
  const AliasSessionState({required this.session});

  final AliasSessionEntity session;

  @override
  List<Object?> get props => [session];
}
