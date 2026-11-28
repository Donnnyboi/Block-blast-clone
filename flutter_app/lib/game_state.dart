import 'dart:math';

import 'package:flutter/foundation.dart';

import 'models/board.dart';
import 'models/piece.dart';
import 'services/high_score_storage.dart';

enum GameMode { classic, chaos }

class GameState extends ChangeNotifier {
  GameState(this.mode) {
    reset();
  }

  final GameMode mode;
  late GameBoard board;
  late List<Piece?> hand;
  int score = 0;
  int combo = 0;
  int movesSinceLine = 0;
  int? selectedPiece;
  bool gameOver = false;

  int get boardSize => mode == GameMode.chaos ? 10 : 8;
  int get handSize => mode == GameMode.chaos ? 5 : 3;
  String get modeName => mode == GameMode.chaos ? 'chaos' : 'classic';

  void reset() {
    board = GameBoard(boardSize);
    hand = randomHand(handSize, Random());
    score = 0;
    combo = 0;
    movesSinceLine = 0;
    selectedPiece = null;
    gameOver = false;
    notifyListeners();
  }

  void selectPiece(int index) {
    if (hand[index] != null && !gameOver) {
      selectedPiece = index;
      board.clearHoverBlocks();
      notifyListeners();
    }
  }

  bool canDrop(int row, int column) {
    final index = selectedPiece;
    return index != null &&
        hand[index] != null &&
        board.canPlace(hand[index]!, row, column);
  }

  void previewDrop(int row, int column) {
    final index = selectedPiece;
    if (index == null || !canDrop(row, column)) return;
    board.clearHoverBlocks();
    board.place(hand[index]!, row, column, BoardBlockType.hovered);
    notifyListeners();
  }

  void placeSelected(int row, int column) {
    final index = selectedPiece;
    if (index == null || !canDrop(row, column)) return;
    final piece = hand[index]!;
    board.clearHoverBlocks();
    board.place(piece, row, column, BoardBlockType.filled);
    final lines = board.breakLines();
    score += piece.blockCount;
    if (lines > 0) {
      combo += lines;
      movesSinceLine = 0;
      score += (lines * boardSize * (combo / 2) * piece.blockCount).round();
    } else {
      movesSinceLine++;
      if (movesSinceLine >= handSize) combo = 0;
    }
    hand[index] = null;
    if (hand.every((piece) => piece == null)) {
      hand = randomHand(handSize);
    }
    selectedPiece = null;
    gameOver = !_hasAnyMove();
    if (gameOver) {
      HighScoreStorage()
          .save(
        HighScore(
          score: score,
          date: DateTime.now(),
          mode: modeName,
        ),
      )
          .catchError((error) {
        debugPrint('Unable to save high score: $error');
      });
    }
    notifyListeners();
  }

  bool _hasAnyMove() {
    for (final piece in hand) {
      if (piece != null && board.possiblePlacements(piece).isNotEmpty) {
        return true;
      }
    }
    return false;
  }
}
