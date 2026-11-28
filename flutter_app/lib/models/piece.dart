import 'dart:math';

import 'package:flutter/material.dart';

class Piece {
  const Piece({
    required this.matrix,
    required this.distributionPoints,
    required this.color,
  });

  final List<List<int>> matrix;
  final double distributionPoints;
  final Color color;

  int get blockCount => matrix.fold(
        0,
        (count, row) => count + row.where((cell) => cell == 1).length,
      );
}

class PieceShape {
  const PieceShape(this.matrix, this.distributionPoints);

  final List<List<int>> matrix;
  final double distributionPoints;
}

const pieceColors = <Color>[
  Color(0xffe38f10),
  Color(0xffba1326),
  Color(0xff109e28),
  Color(0xff1438b8),
  Color(0xff651394),
  Color(0xff1fa5de),
];

const pieceShapes = <PieceShape>[
  PieceShape([
    [1, 0, 0],
    [1, 1, 1]
  ], 2),
  PieceShape([
    [1, 1],
    [1, 0],
    [1, 0]
  ], 2),
  PieceShape([
    [1, 1, 1],
    [1, 0, 0]
  ], 2),
  PieceShape([
    [1, 1],
    [0, 1],
    [0, 1]
  ], 2),
  PieceShape([
    [0, 0, 1],
    [1, 1, 1]
  ], 2),
  PieceShape([
    [1, 0],
    [1, 0],
    [1, 1]
  ], 2),
  PieceShape([
    [1, 1, 1],
    [1, 0, 0]
  ], 2),
  PieceShape([
    [1, 1],
    [0, 1],
    [0, 1]
  ], 2),
  PieceShape([
    [1, 1, 1],
    [0, 1, 0]
  ], 1.5),
  PieceShape([
    [1, 0],
    [1, 1],
    [1, 0]
  ], 1.5),
  PieceShape([
    [0, 1, 0],
    [1, 1, 1]
  ], 1.5),
  PieceShape([
    [0, 1],
    [1, 1],
    [0, 1]
  ], 1.5),
  PieceShape([
    [0, 1, 1],
    [1, 1, 0]
  ], 1),
  PieceShape([
    [1, 0],
    [1, 1],
    [0, 1]
  ], 1),
  PieceShape([
    [1, 1, 0],
    [0, 1, 1]
  ], 1),
  PieceShape([
    [0, 1],
    [1, 1],
    [1, 0]
  ], 1),
  PieceShape([
    [1, 1, 1],
    [1, 1, 1],
    [1, 1, 1]
  ], 3),
  PieceShape([
    [1, 1],
    [1, 1]
  ], 6),
  PieceShape([
    [1],
    [1],
    [1],
    [1]
  ], 2),
  PieceShape([
    [1, 1, 1, 1]
  ], 2),
  PieceShape([
    [1],
    [1],
    [1]
  ], 4),
  PieceShape([
    [1, 1, 1]
  ], 4),
  PieceShape([
    [1],
    [1]
  ], 2),
  PieceShape([
    [1, 1]
  ], 2),
];

final _totalDistributionPoints = pieceShapes.fold<double>(
  0,
  (total, piece) => total + piece.distributionPoints,
);

Piece randomPiece([Random? random]) {
  final generator = random ?? Random();
  var position = generator.nextDouble() * _totalDistributionPoints;
  var selected = pieceShapes.last;
  for (final shape in pieceShapes) {
    position -= shape.distributionPoints;
    if (position < 0) {
      selected = shape;
      break;
    }
  }
  return Piece(
    matrix: selected.matrix,
    distributionPoints: selected.distributionPoints,
    color: pieceColors[generator.nextInt(pieceColors.length)],
  );
}

List<Piece?> randomHand(int size, [Random? random]) =>
    List.generate(size, (_) => randomPiece(random));
