import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../l10n/strings/common_strings.dart';

/// Most words in a note, message, review or reason.
const noteWords = 200;

/// Most letters in the same text, so it can't be endless without spaces.
const noteLetters = 2000;

/// For reviews (the server takes 1000) and for reasons that are also sent as
/// a notification, which has to stay under 4 KB in Nepali too.
const shortNoteLetters = 1000;

final _word = RegExp(r'\S+');

int countWords(String text) => _word.allMatches(text).length;

/// "12/200 words", or the letters when those run out first.
String wordCounter(CommonStrings s, String text, int maxWords,
        [int? maxLetters]) =>
    maxLetters != null && text.length >= maxLetters * .9
        ? s.letterCount(text.length, maxLetters)
        : s.wordCount(countWords(text), maxWords);

/// Stops typing after [max] words and keeps the first [max] of a pasted text.
class WordLimitFormatter extends TextInputFormatter {
  const WordLimitFormatter(this.max);

  final int max;

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final before = countWords(oldValue.text);
    final now = countWords(newValue.text);
    if (now <= max || now <= before) return newValue;
    // Some keyboards build a word in steps; cut only once it is finished.
    if (newValue.isComposingRangeValid &&
        LengthLimitingTextInputFormatter.getDefaultMaxLengthEnforcement(
                defaultTargetPlatform) ==
            MaxLengthEnforcement.truncateAfterCompositionEnds) {
      return newValue;
    }
    if (before >= max) return oldValue;
    final end = _word.allMatches(newValue.text).elementAt(max - 1).end;
    final cursor = newValue.selection.extentOffset;
    return TextEditingValue(
      text: newValue.text.substring(0, end),
      selection: TextSelection.collapsed(
          offset: cursor < 0 || cursor > end ? end : cursor),
    );
  }
}
