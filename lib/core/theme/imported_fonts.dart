import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../utils/logger_helper.dart';
import 'app_fonts.dart';

/// Fonts the user imported. The files in `documents/fonts` are the whole
/// record: each is registered with the engine at startup, and files that
/// share a name up to the first '-' form one family with several weights.
class ImportedFonts {
  static final families = ValueNotifier<List<String>>(const []);

  static Future<Directory> _dir() async => Directory(
    p.join((await getApplicationDocumentsDirectory()).path, 'fonts'),
  );

  static String familyOf(String fileName) {
    final base = p.basenameWithoutExtension(fileName);
    final stem = base.split('-').first.split('[').first.trim();
    final name = stem.isEmpty ? base : stem;
    // Loading into a built-in family would mix the two files.
    return AppFonts.builtInFamilies.contains(name) ? '$name (imported)' : name;
  }

  /// TrueType and OpenType signatures. The engine silently ignores anything
  /// else, which would leave a family in the list that draws nothing.
  static bool isFont(List<int> head) {
    if (head.length < 4) return false;
    final tag = String.fromCharCodes(head.take(4));
    return tag == '\x00\x01\x00\x00' || tag == 'OTTO' || tag == 'true';
  }

  static Future<Map<String, List<File>>> _files() async {
    final dir = await _dir();
    final byFamily = <String, List<File>>{};
    if (!await dir.exists()) return byFamily;
    await for (final entry in dir.list()) {
      if (entry is File) {
        (byFamily[familyOf(entry.path)] ??= []).add(entry);
      }
    }
    return byFamily;
  }

  static Future<void> load() async {
    try {
      final byFamily = await _files();
      for (final MapEntry(key: family, value: files) in byFamily.entries) {
        final loader = FontLoader(family);
        for (final file in files) {
          loader.addFont(file.readAsBytes().then(ByteData.sublistView));
        }
        await loader.load();
      }
      families.value = byFamily.keys.toList()..sort();
    } catch (e, s) {
      LoggerHelper.write('ImportedFonts: load failed', e, s);
    }
  }

  /// Lets the user pick font files and adds the valid ones. False when files
  /// were picked but none could be added.
  static Future<bool> pick() async {
    try {
      // FileType.any: Android has no reliable MIME type for .ttf/.otf.
      final picked = await FilePicker.pickFiles();
      if (picked.isEmpty) return true;
      final dir = await _dir();
      await dir.create(recursive: true);
      var added = 0;
      for (final file in picked) {
        final path = file.path;
        if (path == null) continue;
        final bytes = await File(path).readAsBytes();
        if (!isFont(bytes)) continue;
        await File(p.join(dir.path, p.basename(file.name))).writeAsBytes(bytes);
        added++;
      }
      await load();
      return added > 0;
    } catch (e, s) {
      LoggerHelper.write('ImportedFonts: import failed', e, s);
      return false;
    }
  }

  /// Deletes [family]'s files. The engine keeps drawing it until restart, so
  /// callers must also move any setting off it.
  static Future<void> remove(String family) async {
    try {
      for (final file in (await _files())[family] ?? const <File>[]) {
        await file.delete();
      }
      families.value = [...families.value]..remove(family);
    } catch (e, s) {
      LoggerHelper.write('ImportedFonts: remove failed', e, s);
    }
  }
}
