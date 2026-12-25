import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaja_attariya/core/l10n/s.dart';
import 'package:khaja_attariya/core/theme/app_theme.dart';
import 'package:khaja_attariya/core/utils/validators.dart';
import 'package:khaja_attariya/core/utils/word_limit.dart';
import 'package:khaja_attariya/shared/widgets/app_text_field.dart';

String _words(int n) => [for (var i = 1; i <= n; i++) 'w$i'].join(' ');

TextEditingValue _at(String text, [int? cursor]) => TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: cursor ?? text.length));

void main() {
  const limit = WordLimitFormatter(noteWords);

  test('counts words in English and Nepali', () {
    expect(countWords(''), 0);
    expect(countWords('  no onions,\n please '), 3);
    expect(countWords('प्याज नराख्नुहोस् है'), 3);
  });

  test('word 201 is not accepted, word 200 can still be finished', () {
    final full = _at(_words(200));
    expect(limit.formatEditUpdate(full, _at('${full.text}s')).text,
        '${full.text}s');
    expect(limit.formatEditUpdate(full, _at('${full.text} ')).text,
        '${full.text} ');
    expect(limit.formatEditUpdate(_at('${full.text} '), _at('${full.text} x')),
        _at('${full.text} '));
  });

  test('a long pasted text keeps its first 200 words', () {
    final pasted = limit.formatEditUpdate(_at(''), _at(_words(350)));
    expect(pasted.text, _words(200));
    expect(pasted.selection.extentOffset, pasted.text.length);
  });

  test('a text that is already too long can be shortened', () {
    expect(limit.formatEditUpdate(_at(_words(230)), _at(_words(229))).text,
        _words(229));
  });

  test('a word that is still being built is left alone on iPhone', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final old = _at('${_words(200)} ');
    final text = '${old.text}क';
    final typing = _at(text).copyWith(
        composing: TextRange(start: old.text.length, end: text.length));
    expect(limit.formatEditUpdate(old, typing), typing);
    expect(limit.formatEditUpdate(old, _at(text)).text, old.text);
  });

  test('the form refuses more than 200 words', () {
    final note = AppValidators(S.en.common).note('Message', min: 10);
    expect(note(_words(200)), isNull);
    expect(note(_words(201)), 'Message must be at most 200 words');
    expect(note('short'), 'Message must be at least 10 characters');
    expect(note(''), isNotNull);
    expect(AppValidators(S.ne.common).note('सन्देश')(_words(201)),
        'सन्देश बढीमा 200 शब्दको हुनुपर्छ');
  });

  testWidgets('the box counts words and stops at 200', (tester) async {
    final text = TextEditingController();
    addTearDown(text.dispose);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.lightTheme,
      home: Scaffold(
        body: AppTextField(
            label: 'Note',
            controller: text,
            maxLines: 4,
            maxLength: noteLetters,
            maxWords: noteWords),
      ),
    ));
    expect(find.text('0/200 words'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'No onions please');
    await tester.pump();
    expect(find.text('3/200 words'), findsOneWidget);

    await tester.enterText(find.byType(TextField), _words(260));
    await tester.pump();
    expect(text.text, _words(200));
    expect(find.text('200/200 words'), findsOneWidget);
  });

  test('letters are counted when they run out first', () {
    final s = S.en.common;
    expect(wordCounter(s, 'a' * 950, noteWords, shortNoteLetters),
        '950/1000 letters');
    expect(
        wordCounter(s, 'a' * 100, noteWords, shortNoteLetters), '1/200 words');
  });

  test('every big text box is limited to 200 words', () {
    // Shorter than 200 words already: two addresses, two descriptions.
    const short = [
      'address_form_sheet.dart',
      'delivery_address_line.dart',
      'coupon_form.dart',
      'menu_item_form_page.dart',
      'restaurant_details_form.dart',
    ];
    final box = RegExp(r'(AppTextField|showAppPromptDialog| TextField)\(');
    final open = <String>[];
    for (final f in Directory('lib/features').listSync(recursive: true)) {
      if (f is! File ||
          !f.path.endsWith('.dart') ||
          short.any(f.path.endsWith)) {
        continue;
      }
      final code = f.readAsStringSync();
      for (final m in box.allMatches(code)) {
        var depth = 1, end = m.end;
        while (depth > 0) {
          final c = code[end++];
          if (c == '(') depth++;
          if (c == ')') depth--;
        }
        final args = code.substring(m.end, end);
        if (RegExp(r'maxLines: ([2-9]|null)').hasMatch(args) &&
            !args.contains('noteWords')) {
          open.add('${f.path}: ${args.split('\n').first}');
        }
      }
    }
    expect(open, isEmpty);
  });
}
