# Looper patch

Copy of bonsoir_linux 7.1.0 from pub.dev, without `scripts/`.

Every discovery opened two D-Bus connections (its own and one to read the Avahi version) and closed neither. Looper Connect scans every few seconds, so the app reached the limit of 256 connections per user and discovery failed with `LimitsExceeded`.

- `lib/src/actions/action.dart`: `stop()` closes the D-Bus connection; events that arrive after that are dropped.
- `lib/src/actions/discovery/discovery.dart`: the version check uses the discovery's own connection; `stop()` works on a discovery that never got ready.
- `pubspec.yaml`: no `resolution: workspace`.

Drop this copy once a bonsoir_linux release closes its connections.
