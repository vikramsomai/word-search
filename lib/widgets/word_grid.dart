import 'dart:math';
import 'package:flutter/material.dart';
import '../models/word_entry.dart';
import '../providers/game_provider.dart';

class WordGrid extends StatefulWidget {
  final GameProvider game;
  const WordGrid({super.key, required this.game});

  @override
  State<WordGrid> createState() => _WordGridState();
}

class _WordGridState extends State<WordGrid> {
  int? _startRow, _startCol;
  int? _endRow, _endCol;

  static const List<List<int>> _octants = [
    [0, 1],   // 0: East
    [1, 1],   // 1: South-East
    [1, 0],   // 2: South
    [1, -1],  // 3: South-West
    [0, -1],  // 4: West
    [-1, -1], // 5: North-West
    [-1, 0],  // 6: North
    [-1, 1],  // 7: North-East
  ];

  void _onPointerDown(PointerDownEvent d, double cellSize, int size) {
    final r = (d.localPosition.dy / cellSize).floor().clamp(0, size - 1);
    final c = (d.localPosition.dx / cellSize).floor().clamp(0, size - 1);
    _startRow = r;
    _startCol = c;
    _endRow = r;
    _endCol = c;

    widget.game.updateSelection([r * size + c]);
    setState(() {});
  }

  void _onPointerMove(PointerMoveEvent d, double cellSize, int size) {
    if (_startRow == null || _startCol == null) return;

    final startCenter = Offset(
      (_startCol! + 0.5) * cellSize,
      (_startRow! + 0.5) * cellSize,
    );

    final dx = d.localPosition.dx - startCenter.dx;
    final dy = d.localPosition.dy - startCenter.dy;
    final dist = sqrt(dx * dx + dy * dy);

    if (dist < cellSize * 0.35) {
      _endRow = _startRow;
      _endCol = _startCol;
      widget.game.updateSelection([_startRow! * size + _startCol!]);
      setState(() {});
      return;
    }

    // Snap to 8 directions (sectors of pi/4)
    double angle = atan2(dy, dx);
    if (angle < 0) angle += 2 * pi;
    final octantIndex = ((angle + (pi / 8)) / (pi / 4)).floor() % 8;
    final dir = _octants[octantIndex];
    final dr = dir[0];
    final dc = dir[1];

    // Calculate step count based on projection
    int steps;
    if (dr == 0) {
      steps = (dx.abs() / cellSize + 0.15).floor();
    } else if (dc == 0) {
      steps = (dy.abs() / cellSize + 0.15).floor();
    } else {
      steps = (max(dx.abs(), dy.abs()) / cellSize + 0.15).floor();
    }

    // Clamp steps so we don't exceed the grid bounds
    int maxSteps = size;
    if (dr > 0) maxSteps = min(maxSteps, (size - 1 - _startRow!) ~/ dr);
    if (dr < 0) maxSteps = min(maxSteps, _startRow! ~/ (-dr));
    if (dc > 0) maxSteps = min(maxSteps, (size - 1 - _startCol!) ~/ dc);
    if (dc < 0) maxSteps = min(maxSteps, _startCol! ~/ (-dc));

    steps = steps.clamp(0, maxSteps);
    _endRow = _startRow! + steps * dr;
    _endCol = _startCol! + steps * dc;

    final newSelection = <int>[];
    for (int i = 0; i <= steps; i++) {
      final cellR = _startRow! + i * dr;
      final cellC = _startCol! + i * dc;
      newSelection.add(cellR * size + cellC);
    }

    widget.game.updateSelection(newSelection);
    setState(() {});
  }

  void _onPointerUp(PointerUpEvent d) {
    widget.game.checkSelection();
    _startRow = null;
    _startCol = null;
    _endRow = null;
    _endCol = null;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.game.puzzle;
    if (p == null) return const SizedBox.shrink();
    final size = p.size;

    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (ctx, cons) {
          final cellSize = cons.maxWidth / size;
          return Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (d) => _onPointerDown(d, cellSize, size),
            onPointerMove: (d) => _onPointerMove(d, cellSize, size),
            onPointerUp: _onPointerUp,
            child: CustomPaint(
              size: Size(cons.maxWidth, cons.maxWidth),
              painter: GridPainter(
                puzzle: p,
                game: widget.game,
                startRow: _startRow,
                startCol: _startCol,
                endRow: _endRow,
                endCol: _endCol,
                cellSize: cellSize,
              ),
            ),
          );
        },
      ),
    );
  }
}

class GridPainter extends CustomPainter {
  final Puzzle puzzle;
  final GameProvider game;
  final int? startRow, startCol, endRow, endCol;
  final double cellSize;

  // Set of all cell indices covered by found words
  late final Set<int> _solvedCells;

  GridPainter({
    required this.puzzle,
    required this.game,
    required this.startRow,
    required this.startCol,
    required this.endRow,
    required this.endCol,
    required this.cellSize,
  }) {
    _solvedCells = <int>{};
    for (final w in puzzle.words) {
      if (!game.foundWords.contains(w.word)) continue;
      for (int i = 0; i < w.word.length; i++) {
        final r = w.startRow + w.dRow * i;
        final c = w.startCol + w.dCol * i;
        _solvedCells.add(r * puzzle.size + c);
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final tp = TextPainter(textDirection: TextDirection.ltr);

    // 1. Draw subtle tile slots
    final tilePaint = Paint()
      ..color = const Color(0xFFCBD5E1).withOpacity(0.35)
      ..style = PaintingStyle.fill;

    const tilePadding = 1.5;
    for (int r = 0; r < puzzle.size; r++) {
      for (int c = 0; c < puzzle.size; c++) {
        final rect = Rect.fromLTWH(
          c * cellSize + tilePadding,
          r * cellSize + tilePadding,
          cellSize - tilePadding * 2,
          cellSize - tilePadding * 2,
        );
        final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(8));
        canvas.drawRRect(rrect, tilePaint);
      }
    }

    // 2. Draw Found Words (Vibrant solid-colored capsules matching reference game)
    for (final w in puzzle.words) {
      if (!game.foundWords.contains(w.word)) continue;
      final color = game.getColorForWord(w.word);

      final startOffset = Offset(
        (w.startCol + 0.5) * cellSize,
        (w.startRow + 0.5) * cellSize,
      );
      final endOffset = Offset(
        (w.startCol + w.dCol * (w.word.length - 1) + 0.5) * cellSize,
        (w.startRow + w.dRow * (w.word.length - 1) + 0.5) * cellSize,
      );

      // Capsule body (solid and vibrant)
      final fillPaint = Paint()
        ..color = color.withOpacity(0.88)
        ..strokeWidth = cellSize * 0.76
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      canvas.drawLine(startOffset, endOffset, fillPaint);

      // Capsule shadow border
      final strokePaint = Paint()
        ..color = Colors.black.withOpacity(0.12)
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      canvas.drawLine(startOffset, endOffset, strokePaint);
    }

    // 3. Draw Active Drag Selection Capsule
    if (startRow != null && startCol != null && endRow != null && endCol != null) {
      final startOffset = Offset(
        (startCol! + 0.5) * cellSize,
        (startRow! + 0.5) * cellSize,
      );
      final endOffset = Offset(
        (endCol! + 0.5) * cellSize,
        (endRow! + 0.5) * cellSize,
      );

      const activeColor = Color(0xFF1E88E5);

      final dragPaint = Paint()
        ..color = activeColor.withOpacity(0.75)
        ..strokeWidth = cellSize * 0.76
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      canvas.drawLine(startOffset, endOffset, dragPaint);
    }

    // 4. Draw Hint Highlight (Golden yellow circle around letter)
    if (game.highlightedHintIndex != null) {
      final hintIdx = game.highlightedHintIndex!;
      final hr = hintIdx ~/ puzzle.size;
      final hc = hintIdx % puzzle.size;
      final center = Offset((hc + 0.5) * cellSize, (hr + 0.5) * cellSize);

      final hintCirclePaint = Paint()
        ..color = const Color(0xFFFFA000)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(center, cellSize * 0.38, hintCirclePaint);

      final hintRingPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawCircle(center, cellSize * 0.38, hintRingPaint);
    }

    // 5. Draw Letters (Letters inside solved/active capsules turn pure white!)
    for (int r = 0; r < puzzle.size; r++) {
      for (int c = 0; c < puzzle.size; c++) {
        final idx = r * puzzle.size + c;
        final letter = puzzle.grid[idx];
        final isSolved = _solvedCells.contains(idx);
        final isSelected = game.selected.contains(idx);
        final isHint = game.highlightedHintIndex == idx;

        final bool isHighlighted = isSolved || isSelected || isHint;

        final Color textColor = isHighlighted ? Colors.white : const Color(0xFF1A202C);
        final FontWeight fontWeight = isHighlighted ? FontWeight.w900 : FontWeight.w800;
        final double fontSize = cellSize * (isHighlighted ? 0.54 : 0.48);

        tp.text = TextSpan(
          text: letter,
          style: TextStyle(
            fontSize: fontSize,
            color: textColor,
            fontWeight: fontWeight,
            letterSpacing: 0.5,
          ),
        );
        tp.layout();
        final textOffset = Offset(
          c * cellSize + (cellSize - tp.width) / 2,
          r * cellSize + (cellSize - tp.height) / 2,
        );
        tp.paint(canvas, textOffset);
      }
    }
  }

  @override
  bool shouldRepaint(covariant GridPainter oldDelegate) => true;
}
