import 'dart:convert';

import 'package:ekiiyou/data/database_helper.dart';
import 'package:ekiiyou/models/vocabulary_word.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() => DatabaseHelper.ensureInitialized(noIsolate: true));

  group('extractCandidateWord', () {
    test('cleans quotes, punctuation and whitespace', () {
      expect(
        VocabularyWord.extractCandidateWord('  "serendipity," '),
        'serendipity',
      );
      expect(
        VocabularyWord.extractCandidateWord('(ice\n  cream).'),
        'ice cream',
      );
      expect(VocabularyWord.extractCandidateWord("don't"), "don't");
    });

    test('rejects sentences, empty and null', () {
      expect(VocabularyWord.extractCandidateWord(null), '');
      expect(VocabularyWord.extractCandidateWord('...'), '');
      expect(
        VocabularyWord.extractCandidateWord(
          'This is clearly a whole sentence and not a word',
        ),
        '',
      );
    });
  });

  group('importWordsJson', () {
    test('imports in one go, skips duplicates and malformed rows', () async {
      final db = DatabaseHelper.forTesting(inMemoryDatabasePath);
      final now = DateTime.now();
      final existing = VocabularyWord(
        word: 'Apple',
        normalizedWord: 'apple',
        createdAt: now,
        updatedAt: now,
        nextReviewAt: now,
      );
      await db.insertWord(existing);

      final backup = jsonEncode({
        'version': 1,
        'words': [
          existing.toMap(),
          VocabularyWord(
            word: ' Banana ',
            normalizedWord: 'banana',
            audioLocalPath: '/other/device/banana.mp3',
            createdAt: now,
            updatedAt: now,
            nextReviewAt: now,
          ).toMap(),
          'garbage',
          {'word': '   '},
        ],
      });

      final count = await db.importWordsJson(backup);
      expect(count, 1);
      final all = await db.getAllWords();
      expect(all.map((w) => w.normalizedWord).toSet(), {'apple', 'banana'});
      expect(
        all.firstWhere((w) => w.normalizedWord == 'banana').audioLocalPath,
        isNull,
      );
      await db.close();
    });
  });
}
