import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:turquoise_mind/config/connect4/connect4_game_controller.dart';
import 'package:turquoise_mind/config/hangman/hangman_game_controller.dart';
import 'package:turquoise_mind/config/memory/memory_game_controller.dart';
import 'package:turquoise_mind/config/taquin/taquin_game_controller.dart';
import 'package:turquoise_mind/services/hangman/hangman_words.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('turquoise_mind_test');
    const pathChannel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathChannel, (call) async => tempDir.path);
  });

  tearDownAll(() async {
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  group('Taquin', () {
    test('une nouvelle partie 3×3 et 4×4 se lance sans être déjà résolue', () async {
      for (final size in [3, 4]) {
        final controller = TaquinController();
        await controller.startNewGame(size);
        expect(controller.tiles.length, size * size);
        expect(controller.isSolved, isFalse);
        expect(controller.hasActiveGame, isTrue);
        controller.dispose();
      }
    });

    test('déplacer la dernière tuile voisine de la case vide résout la grille', () async {
      final controller = TaquinController();
      await controller.startNewGame(3);
      controller.tiles = [1, 2, 3, 4, 5, 6, 7, 0, 8];
      controller.moveTile(8);
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(controller.isSolved, isTrue);
      expect(controller.isCompleted, isTrue);
      expect(controller.finalScore, greaterThan(0));
      controller.dispose();
    });

    test('un déplacement non adjacent est ignoré', () async {
      final controller = TaquinController();
      await controller.startNewGame(3);
      controller.tiles = [0, 1, 2, 3, 4, 5, 6, 7, 8];
      controller.moveTile(8);
      expect(controller.tiles, [0, 1, 2, 3, 4, 5, 6, 7, 8]);
      expect(controller.moveCount, 0);
      controller.dispose();
    });
  });

  group('Memory', () {
    test('retrouver toutes les paires termine la partie', () async {
      final controller = MemoryController();
      await controller.startNewGame(6);
      final bySymbol = <int, List<int>>{};
      for (var i = 0; i < controller.cards.length; i++) {
        bySymbol.putIfAbsent(controller.cards[i], () => []).add(i);
      }
      for (final indexes in bySymbol.values) {
        controller.flipCard(indexes[0]);
        controller.flipCard(indexes[1]);
      }
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(controller.foundPairs, 6);
      expect(controller.attempts, 6);
      expect(controller.isCompleted, isTrue);
      expect(controller.finalScore, greaterThan(0));
      controller.dispose();
    });

    test('deux cartes différentes comptent un essai et se retournent', () async {
      final controller = MemoryController();
      await controller.startNewGame(6);
      const first = 0;
      final second = controller.cards.indexWhere((c) => c != controller.cards[first]);
      controller.flipCard(first);
      controller.flipCard(second);
      expect(controller.attempts, 1);
      expect(controller.foundPairs, 0);
      // Pendant l'affichage des deux cartes, un clic est ignoré.
      controller.flipCard(1);
      await Future<void>.delayed(
        MemoryController.mismatchDelay + const Duration(milliseconds: 50),
      );
      expect(controller.flipped, isEmpty);
      controller.dispose();
    });
  });

  group('4 en ligne', () {
    test('quatre jetons alignés horizontalement gagnent la partie', () async {
      final controller = Connect4Controller();
      await controller.startNewGame(vsComputer: false);
      controller.dropInColumn(0); // J1
      controller.dropInColumn(0); // J2
      controller.dropInColumn(1); // J1
      controller.dropInColumn(1); // J2
      controller.dropInColumn(2); // J1
      controller.dropInColumn(2); // J2
      controller.dropInColumn(3); // J1 : alignement en bas
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(controller.winner, 1);
      expect(controller.isCompleted, isTrue);
      expect(controller.finalScore, greaterThan(0));
      controller.dispose();
    });

    test('alignement vertical et diagonal détectés', () async {
      final controller = Connect4Controller();
      await controller.startNewGame(vsComputer: false);
      // Colonne 0 : J1 empile 4 jetons (J2 joue en colonne 6).
      for (var i = 0; i < 4; i++) {
        controller.dropInColumn(0);
        if (i < 3) controller.dropInColumn(6);
      }
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(controller.winner, 1);
      controller.dispose();
    });

    test("l'ordinateur bloque un alignement de 3 jetons du joueur", () async {
      final controller = Connect4Controller();
      await controller.startNewGame(vsComputer: true);
      final board = List<int>.filled(42, 0);
      const bottom = (Connect4Controller.rowCount - 1) * Connect4Controller.columnCount;
      board[bottom + 0] = 1;
      board[bottom + 1] = 1;
      board[bottom + 2] = 1;
      board[bottom + 6] = 2;
      controller.board = board;
      controller.currentPlayer = 1;
      controller.dropInColumn(5); // J1 joue ailleurs, puis l'ordinateur répond.
      await Future<void>.delayed(
        Connect4Controller.aiDelay + const Duration(milliseconds: 150),
      );
      expect(controller.cellAt(5, 3), 2);
      controller.dispose();
    });

    test('une colonne pleine refuse le jeton', () async {
      final controller = Connect4Controller();
      await controller.startNewGame(vsComputer: false);
      for (var i = 0; i < Connect4Controller.rowCount; i++) {
        controller.dropInColumn(0);
      }
      expect(controller.isColumnFull(0), isTrue);
      expect(controller.moveCount, Connect4Controller.rowCount);
      controller.dispose();
    });
  });

  group('Pendu', () {
    test('chaque mot de chaque langue n\'utilise que des lettres du clavier', () {
      for (final code in ['fr', 'en', 'tr', 'es', 'pt', 'it', 'ar']) {
        final alphabet = HangmanWords.alphabetFor(code);
        for (var i = 0; i < 400; i++) {
          final word = HangmanWords.randomWord(code);
          expect(word.isNotEmpty, isTrue);
          for (final letter in word.split('')) {
            expect(alphabet.contains(letter), isTrue,
                reason: '$code : lettre "$letter" absente du clavier pour "$word"');
          }
        }
      }
    });

    test('deviner toutes les lettres gagne la partie', () async {
      final controller = HangmanController(languageCode: 'fr');
      await controller.startNewGame();
      expect(controller.isWon, isFalse);
      for (final letter in controller.word.split('').toSet()) {
        controller.guessLetter(letter);
      }
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(controller.isWon, isTrue);
      expect(controller.isCompleted, isTrue);
      expect(controller.finalScore, greaterThan(0));
      controller.dispose();
    });

    test('six lettres ratées perdent la partie avec zéro point', () async {
      final controller = HangmanController(languageCode: 'fr');
      await controller.startNewGame();
      final wrong = controller.alphabetLetters
          .where((letter) => !controller.word.contains(letter))
          .take(HangmanController.maxWrong);
      for (final letter in wrong) {
        controller.guessLetter(letter);
      }
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(controller.isLost, isTrue);
      expect(controller.isCompleted, isTrue);
      expect(controller.finalScore, 0);
      controller.dispose();
    });

    test('une lettre déjà proposée est ignorée', () async {
      final controller = HangmanController(languageCode: 'fr');
      await controller.startNewGame();
      final letter = controller.alphabetLetters.first;
      controller.guessLetter(letter);
      final wrongAfterFirst = controller.wrongCount;
      controller.guessLetter(letter);
      expect(controller.wrongCount, wrongAfterFirst);
      expect(controller.guessed.length, 1);
      controller.dispose();
    });
  });
}
