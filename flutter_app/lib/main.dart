import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'game_state.dart';
import 'models/board.dart';
import 'models/piece.dart';
import 'services/high_score_storage.dart';

void main() {
  runApp(const BlockerinoApp());
}

class BlockerinoApp extends StatelessWidget {
  const BlockerinoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Blockerino',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        fontFamily: 'Silkscreen',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff651394),
          brightness: Brightness.dark,
        ),
      ),
      home: const MainMenuScreen(),
    );
  }
}

class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'BLOCKERINO',
                  style: TextStyle(
                    fontFamily: 'PressStart2P',
                    fontSize: 27,
                    color: Color(0xffe38f10),
                  ),
                ),
                const SizedBox(height: 48),
                _MenuButton(
                  label: 'CLASSIC',
                  onPressed: () => _openGame(context, GameMode.classic),
                ),
                _MenuButton(
                  label: 'CHAOS',
                  onPressed: () => _openGame(context, GameMode.chaos),
                ),
                _MenuButton(
                  label: 'HIGH SCORES',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const HighScoresScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openGame(BuildContext context, GameMode mode) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => GameScreen(mode: mode)),
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            side: const BorderSide(color: Color(0xff651394), width: 2),
            padding: const EdgeInsets.all(18),
          ),
          child: Text(label),
        ),
      ),
    );
  }
}

class GameScreen extends StatelessWidget {
  const GameScreen({required this.mode, super.key});

  final GameMode mode;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => GameState(mode),
      child: const _GameView(),
    );
  }
}

class _GameView extends StatelessWidget {
  const _GameView();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameState>();
    return Scaffold(
      appBar: AppBar(
        title: Text(state.mode == GameMode.chaos ? 'CHAOS' : 'CLASSIC'),
        actions: [
          IconButton(
            onPressed: state.reset,
            tooltip: 'Restart',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final boardWidth =
                (constraints.maxWidth - 32).clamp(240.0, 520.0).toDouble();
            return Column(
              children: [
                _Hud(state: state),
                const SizedBox(height: 12),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        SizedBox(
                          width: boardWidth,
                          height: boardWidth,
                          child: BoardGrid(state: state),
                        ),
                        const SizedBox(height: 20),
                        HandView(state: state),
                        if (state.gameOver) const _GameOverBanner(),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Hud extends StatelessWidget {
  const _Hud({required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _Stat(label: 'SCORE', value: '${state.score}'),
        _Stat(label: 'COMBO', value: '${state.combo}'),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        Text(
          value,
          style: const TextStyle(fontSize: 22, color: Color(0xffe38f10)),
        ),
      ],
    );
  }
}

class BoardGrid extends StatelessWidget {
  const BoardGrid({required this.state, super.key});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    final size = state.board.size;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: size,
        ),
        itemCount: size * size,
        itemBuilder: (context, index) {
          final row = index ~/ size;
          final column = index % size;
          return DragTarget<Piece>(
            onWillAcceptWithDetails: (details) {
              final piece = details.data;
              final pieceIndex = state.hand.indexOf(piece);
              if (pieceIndex >= 0) state.selectPiece(pieceIndex);
              return state.canDrop(row, column);
            },
            onAcceptWithDetails: (_) => state.placeSelected(row, column),
            builder: (context, candidates, rejected) {
              return BlockTile(
                block: state.board.cells[row][column],
                highlighted: candidates.isNotEmpty,
              );
            },
          );
        },
      ),
    );
  }
}

class BlockTile extends StatelessWidget {
  const BlockTile({
    required this.block,
    this.highlighted = false,
    super.key,
  });

  final BoardBlock block;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final filled = block.type != BoardBlockType.empty &&
        block.type != BoardBlockType.hoveredBreakEmpty;
    final color = filled ? block.color : Colors.transparent;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 100),
      margin: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        color: highlighted
            ? Colors.white.withValues(alpha: 0.25)
            : color.withValues(alpha: filled ? 1 : 0),
        border: Border.all(
          color: filled ? color.withValues(alpha: 0.8) : Colors.grey.shade900,
          width: filled ? 3 : 1,
        ),
      ),
    );
  }
}

class HandView extends StatelessWidget {
  const HandView({required this.state, super.key});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 18,
      runSpacing: 18,
      children: [
        for (var index = 0; index < state.hand.length; index++)
          if (state.hand[index] != null)
            Builder(
              builder: (context) {
                final piece = state.hand[index]!;
                return Draggable<Piece>(
                  data: piece,
                  feedback: Material(
                    color: Colors.transparent,
                    child: PieceView(piece: piece, blockSize: 30),
                  ),
                  childWhenDragging: Opacity(
                    opacity: 0.25,
                    child: PieceView(piece: piece, blockSize: 24),
                  ),
                  child: GestureDetector(
                    onTap: () => state.selectPiece(index),
                    child: PieceView(
                      piece: piece,
                      blockSize: state.selectedPiece == index ? 30 : 24,
                    ),
                  ),
                );
              },
            ),
      ],
    );
  }
}

class PieceView extends StatelessWidget {
  const PieceView({
    required this.piece,
    required this.blockSize,
    super.key,
  });

  final Piece piece;
  final double blockSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: blockSize * 4,
      height: blockSize * 4,
      child: Stack(
        children: [
          for (var row = 0; row < piece.matrix.length; row++)
            for (var column = 0; column < piece.matrix[row].length; column++)
              if (piece.matrix[row][column] == 1)
                Positioned(
                  top: row * blockSize,
                  left: column * blockSize,
                  width: blockSize,
                  height: blockSize,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: piece.color,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.35),
                        width: 2,
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

class _GameOverBanner extends StatelessWidget {
  const _GameOverBanner();

  @override
  Widget build(BuildContext context) {
    final state = context.read<GameState>();
    return Column(
      children: [
        const SizedBox(height: 20),
        const Text(
          'GAME OVER',
          style: TextStyle(
            fontFamily: 'PressStart2P',
            color: Color(0xffff3333),
          ),
        ),
        TextButton(onPressed: state.reset, child: const Text('PLAY AGAIN')),
      ],
    );
  }
}

class HighScoresScreen extends StatefulWidget {
  const HighScoresScreen({super.key});

  @override
  State<HighScoresScreen> createState() => _HighScoresScreenState();
}

class _HighScoresScreenState extends State<HighScoresScreen> {
  final storage = HighScoreStorage();
  late Future<List<HighScore>> scores;

  @override
  void initState() {
    super.initState();
    scores = _loadScores();
  }

  Future<List<HighScore>> _loadScores() async {
    final classic = await storage.getScores('classic');
    final chaos = await storage.getScores('chaos');
    return [...classic, ...chaos]..sort((a, b) => b.score.compareTo(a.score));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('HIGH SCORES')),
      body: FutureBuilder<List<HighScore>>(
        future: scores,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final entries = snapshot.data!;
          if (entries.isEmpty) {
            return const Center(child: Text('NO SCORES YET'));
          }
          return ListView.builder(
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              return ListTile(
                leading: Text('${index + 1}'),
                title: Text('${entry.score}'),
                subtitle: Text(entry.mode.toUpperCase()),
              );
            },
          );
        },
      ),
    );
  }
}
