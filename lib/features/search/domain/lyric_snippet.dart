/// The lyric line around the first occurrence of [query] in [lyrics], cut to
/// a short excerpt with "..." where it was trimmed. Null when there is no
/// match.
String? lyricSnippet(String lyrics, String query) {
  final lowerLyrics = lyrics.toLowerCase();
  final lowerQuery = query.toLowerCase();
  final index = lowerLyrics.indexOf(lowerQuery);
  if (index == -1) return null;

  int start = index;
  bool truncatedStart = false;
  while (start > 0 && lyrics[start - 1] != '\n') {
    start--;
    if (index - start > 40) {
      truncatedStart = true;
      break;
    }
  }

  int end = index + query.length;
  bool truncatedEnd = false;
  while (end < lyrics.length && lyrics[end] != '\n') {
    end++;
    if (end - index > 60) {
      truncatedEnd = true;
      break;
    }
  }

  // A cut must not split a surrogate pair (emoji and other characters
  // outside the BMP): half of one is not valid text, and the text engine
  // rejects the snippet when it is drawn.
  // Only a cut can split a pair: a lone trail surrogate at the very start of
  // the lyrics has nothing in front of it to keep, and a lone lead surrogate
  // at the very end has nothing after it to include.
  if (start > 0 && _isTrailSurrogate(lyrics, start)) start--;
  if (end < lyrics.length && _isLeadSurrogate(lyrics, end - 1)) end++;

  String snippet = lyrics.substring(start, end).trim();
  if (truncatedStart) snippet = '...$snippet';
  if (truncatedEnd) snippet = '$snippet...';
  return snippet;
}

bool _isLeadSurrogate(String s, int i) =>
    i >= 0 && i < s.length && (s.codeUnitAt(i) & 0xFC00) == 0xD800;

bool _isTrailSurrogate(String s, int i) =>
    i >= 0 && i < s.length && (s.codeUnitAt(i) & 0xFC00) == 0xDC00;
