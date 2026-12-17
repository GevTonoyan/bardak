import 'package:bardak/features/analytics/domain/entities/analytics_event.dart';

/// How an invite to a friend left the app.
enum InviteMethod {
  /// Through the phone's share sheet.
  shareSheet,

  /// Copied, to paste anywhere.
  copyLink;

  /// How the method is named in analytics.
  String get id => switch (this) {
    shareSheet => 'share_sheet',
    copyLink => 'copy_link',
  };
}

/// The host of an online Sea Battle sent a friend its invite link.
final class ShareInviteEvent extends AnalyticsEvent {
  const ShareInviteEvent({required this.method});

  final InviteMethod method;

  @override
  String get name => 'share';

  @override
  Map<String, Object> get parameters => {
    'content_type': 'sea_battle_invite',
    'method': method.id,
  };
}

/// A friend's invite brought the player into their online Sea Battle
/// room.
final class JoinGroupEvent extends AnalyticsEvent {
  const JoinGroupEvent();

  @override
  String get name => 'join_group';

  @override
  Map<String, Object> get parameters => {'game': 'sea_battle'};
}
