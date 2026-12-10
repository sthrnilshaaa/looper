import 'package:flutter/material.dart';

/// How many typing steps [text] takes: one per user-perceived character, not
/// per UTF-16 code unit, so an emoji is never typed or erased by halves.
int typingLength(String text) => text.characters.length;

/// The first [shown] user-perceived characters of [text] (see [typingLength]).
String typingPrefix(String text, int shown) =>
    text.characters.take(shown.clamp(0, typingLength(text))).toString();
