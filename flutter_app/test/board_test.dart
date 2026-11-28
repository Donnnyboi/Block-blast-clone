import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

import 'package:blockerino_flutter/models/board.dart';
import 'package:blockerino_flutter/models/piece.dart';

void main() {
  test('places a piece and clears a completed row', () {
    final board = GameBoard(3);
    const piece = Piece(
      matrix: [
        [1, 1, 1],
      ],
      distributionPoints: 1,
      color: Color(0xffff0000),
    );

    board.place(piece, 0, 0, BoardBlockType.filled);

    expect(board.breakLines(), 1);
    expect(
      board.cells[0].every((block) => block.type == BoardBlockType.empty),
      isTrue,
    );
  });

  test('rejects overlap and out of bounds placements', () {
    final board = GameBoard(3);
    const piece = Piece(
      matrix: [
        [1, 1],
        [1, 1],
      ],
      distributionPoints: 1,
      color: Color(0xffff0000),
    );

    board.place(piece, 0, 0, BoardBlockType.filled);

    expect(board.canPlace(piece, 0, 0), isFalse);
    expect(board.canPlace(piece, 2, 2), isFalse);
  });
}
