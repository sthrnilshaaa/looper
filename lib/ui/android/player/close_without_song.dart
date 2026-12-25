import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/core/utils/activity_log.dart';
import 'package:looper_player/features/playback/presentation/providers/playback/playback_notifier.dart';

/// Closes the page of [context], and any sheet over it, when its song was
/// cleared (a Connect mode change to a side with nothing playing): what is
/// left of a player page without a song is a black screen. Call from build.
///
/// Each player page does this itself, because a page under another one is
/// paused and only learns of the change once it is on top again.
void closePageWithoutSong(BuildContext context, WidgetRef ref) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted || ref.read(playbackProvider).currentSong != null) {
      return;
    }
    final route = ModalRoute.of(context);
    // Already closing, or there is nothing under it to go back to.
    if (route == null || !route.isActive || route.isFirst) return;
    ActivityLog.log('[player] page closed: its song was cleared while open');
    Navigator.of(context)
      ..popUntil((r) => r == route)
      ..pop();
  });
}
