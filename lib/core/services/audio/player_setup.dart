part of 'audio_service.dart';

extension _AudioServiceSetup on AudioService {
  // Listen to media session command streams
  void _attachMediaSessionListeners() {
    DateTime? lastPauseAt;
    DateTime? lastPlayAt;
    void listen(Player p) {
      p.stream.mediaSessionCommands.listen(
        (cmd) {
          try {
            final now = DateTime.now();
            if (cmd is MediaSessionCommandPause) {
              if (lastPauseAt != null &&
                  now.difference(lastPauseAt!).inMilliseconds < 100) {
                return;
              }
              lastPauseAt = now;
            } else if (cmd is MediaSessionCommandPlay) {
              if (lastPlayAt != null &&
                  now.difference(lastPlayAt!).inMilliseconds < 100) {
                return;
              }
              lastPlayAt = now;
            }
            LoggerHelper.write(
              'AudioService: MediaSession command received: $cmd',
            );
            if (cmd is MediaSessionCommandPlay) {
              onPlay?.call();
            } else if (cmd is MediaSessionCommandPause) {
              onPause?.call();
            } else if (cmd is MediaSessionCommandPlayPause) {
              onPlayPause?.call();
            } else if (cmd is MediaSessionCommandNext) {
              onNext?.call();
            } else if (cmd is MediaSessionCommandPrevious) {
              onPrevious?.call();
            } else if (cmd is MediaSessionCommandStop) {
              onStop?.call();
            } else if (cmd is MediaSessionCommandSeekTo) {
              LoggerHelper.write(
                'MediaSessionSeekDiag: cmd=seekTo(${cmd.position.inMilliseconds}ms) '
                'seekable=${p.state.playback.seekable} '
                'partial=${p.state.playback.partiallySeekable} '
                'pbDur=${p.state.playback.duration.inMilliseconds}ms '
                'pbPos=${p.state.playback.position.inMilliseconds}ms '
                'msDur=${p.state.settings.mediaSession?.duration?.inMilliseconds}ms '
                'buffering=${p.state.network.buffering} '
                'completed=${p.state.playback.completed}',
              );
              onSeekApplied?.call(cmd.position);
            } else if (cmd is MediaSessionCommandSeekBy) {
              LoggerHelper.write(
                'MediaSessionSeekDiag: cmd=seekBy(${cmd.offset.inMilliseconds}ms) '
                'seekable=${p.state.playback.seekable} '
                'partial=${p.state.playback.partiallySeekable} '
                'pbDur=${p.state.playback.duration.inMilliseconds}ms '
                'pbPos=${p.state.playback.position.inMilliseconds}ms '
                'msDur=${p.state.settings.mediaSession?.duration?.inMilliseconds}ms '
                'buffering=${p.state.network.buffering} '
                'completed=${p.state.playback.completed}',
              );
              onSeekApplied?.call(player.state.playback.position + cmd.offset);
            } else if (cmd is MediaSessionCommandSetShuffle) {
              onShuffleCommand?.call(cmd.shuffle);
            } else if (cmd is MediaSessionCommandSetRepeatMode) {
              onRepeatCommand?.call(cmd.loop);
            } else if (cmd is MediaSessionCommandLike) {
              onFavoriteToggle?.call();
            }
          } catch (e, stack) {
            LoggerHelper.write(
              'AudioService: Error executing MediaSession command $cmd',
              e,
              stack,
            );
          }
        },
        onError: (err) {
          LoggerHelper.write(
            'AudioService: MediaSession command stream error',
            err,
          );
        },
        cancelOnError: false,
      );
    }

    listen(_playerA);
    listen(_playerB);
  }
}
