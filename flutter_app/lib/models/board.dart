import 'package:flutter/material.dart';

import 'piece.dart';

enum BoardBlockType {
  empty,
  hovered,
  hoveredBreakFilled,
  hoveredBreakEmpty,
  filled,
}

class BoardBlock {
  BoardBlock({
    this.type = BoardBlockType.empty,
    this.color = Colors.transparent,
    this.hoveredBreakColor = Colors.transparent,
  });

  BoardBlockType type;
  Color color;
  Color hoveredBreakColor;
}

class GameBoard {
  GameBoard(this.size)
      : cells = List.generate(
          size,
          (_) => List.generate(size, (_) => BoardBlock()),
        );

  final int size;
  final List<List<BoardBlock>> cells;

  void clearHoverBlocks() {
    for (final row in cells) {
      for (final block in row) {
        if (block.type == BoardBlockType.hovered ||
            block.type == BoardBlockType.hoveredBreakEmpty) {
          block.type = BoardBlockType.empty;
        } else if (block.type == BoardBlockType.hoveredBreakFilled) {
          block.type = BoardBlockType.filled;
        }
      }
    }
  }

  bool canPlace(Piece piece, int row, int column) {
    for (var y = 0; y < piece.matrix.length; y++) {
      for (var x = 0; x < piece.matrix[y].length; x++) {
        if (piece.matrix[y][x] == 1) {
          final boardRow = row + y;
          final boardColumn = column + x;
          if (boardRow < 0 ||
              boardColumn < 0 ||
              boardRow >= size ||
              boardColumn >= size ||
              cells[boardRow][boardColumn].type == BoardBlockType.filled) {
            return false;
          }
        }
      }
    }
    return true;
  }

  void place(Piece piece, int row, int column, BoardBlockType type) {
    for (var y = 0; y < piece.matrix.length; y++) {
      for (var x = 0; x < piece.matrix[y].length; x++) {
        if (piece.matrix[y][x] == 1) {
          final block = cells[row + y][column + x];
          block.type = type;
          block.color = piece.color;
        }
      }
    }
  }

  int breakLines() {
    final rows = <int>[];
    final columns = <int>[];
    for (var row = 0; row < size; row++) {
      if (cells[row].every((block) => block.type == BoardBlockType.filled)) {
        rows.add(row);
      }
    }
    for (var column = 0; column < size; column++) {
      if (cells.every((row) => row[column].type == BoardBlockType.filled)) {
        columns.add(column);
      }
    }
    for (final row in rows) {
      for (final block in cells[row]) {
        block.type = BoardBlockType.empty;
      }
    }
    for (final column in columns) {
      for (final row in cells) {
        row[column].type = BoardBlockType.empty;
      }
    }
    return rows.length + columns.length;
  }

  Set<String> possiblePlacements(Piece piece) {
    final placements = <String>{};
    for (var row = 0; row <= size - piece.matrix.length; row++) {
      for (var column = 0;
          column <= size - piece.matrix.first.length;
          column++) {
        if (canPlace(piece, row, column)) {
          placements.add('$row,$column');
        }
      }
    }
    return placements;
  }
}
