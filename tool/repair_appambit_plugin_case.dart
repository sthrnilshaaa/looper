import 'dart:io';

/// AppAmbit 1.2.x declares `AppAmbitSdkFlutterPlugin` in its pubspec, but
/// publishes the Kotlin source as `AppambitSdkFlutterPlugin.kt`. Flutter's
/// plugin tooling requires the filename to match the declared class exactly.
///
/// Run after the first `pub get` (which downloads the package) and before
/// `flutter pub get` generates the Android plugin registrant.
Future<void> main() async {
  const incorrectName = 'AppambitSdkFlutterPlugin.kt';
  const expectedName = 'AppAmbitSdkFlutterPlugin.kt';
  final environment = Platform.environment;
  final cacheRoot =
      environment['PUB_CACHE'] ??
      (Platform.isWindows
          ? '${environment['LOCALAPPDATA'] ?? ''}${Platform.pathSeparator}Pub'
                '${Platform.pathSeparator}Cache'
          : '${environment['HOME'] ?? ''}${Platform.pathSeparator}.pub-cache');
  final hosted = Directory('$cacheRoot${Platform.pathSeparator}hosted');
  if (!await hosted.exists()) {
    throw StateError('Pub hosted cache not found at ${hosted.path}.');
  }

  var renamed = false;
  var alreadyCorrect = false;
  await for (final entity in hosted.list(recursive: true, followLinks: false)) {
    if (entity is! File) continue;
    final normalizedPath = entity.path.replaceAll(r'\', '/');
    if (!normalizedPath.contains('/appambit_sdk_flutter-') ||
        !normalizedPath.contains('/android/src/main/kotlin/')) {
      continue;
    }

    final fileName = entity.uri.pathSegments.last;
    if (fileName == expectedName) {
      alreadyCorrect = true;
      continue;
    }
    if (fileName != incorrectName) continue;

    final parent = entity.parent;
    final expected = File(
      '${parent.path}${Platform.pathSeparator}$expectedName',
    );
    final siblings = await parent.list(followLinks: false).toList();
    if (siblings.any(
      (sibling) => sibling.uri.pathSegments.last == expectedName,
    )) {
      throw StateError(
        'Both AppAmbit plugin source filenames exist in ${parent.path}; '
        'resolve that conflict before generating plugins.',
      );
    }

    // Rename through an intermediate name so this also works on case-
    // insensitive filesystems such as the Windows CI runner.
    final temporary = File('${entity.path}.casefix-$pid.tmp');
    await entity.rename(temporary.path);
    await temporary.rename(expected.path);
    renamed = true;
  }

  if (!renamed && !alreadyCorrect) {
    throw StateError(
      'AppAmbit 1.2.x was not found in ${hosted.path}. Run pub get first.',
    );
  }
}
