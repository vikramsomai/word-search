import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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

    if (dist < cellSize * 0.28) {
      if (_endRow != _startRow || _endCol != _startCol) {
        _endRow = _startRow;
        _endCol = _startCol;
        widget.game.updateSelection([_startRow! * size + _startCol!]);
        setState(() {});
      }
      return;
    }

    // Snap to 8 directions (sectors of pi/4)
    double angle = atan2(dy, dx);
    if (angle < 0) angle += 2 * pi;
    final octantIndex = ((angle + (pi / 8)) / (pi / 4)).floor() % 8;
    final dir = _octants[octantIndex];
    final dr = dir[0];
    final dc = dir[1];

    // Calculate projected distance along direction
    final double projectedDist;
    if (dr == 0) {
      projectedDist = dx.abs();
    } else if (dc == 0) {
      projectedDist = dy.abs();
    } else {
      projectedDist = (dx.abs() + dy.abs()) / 2.0;
    }

    // Responsive step detection with +0.35 threshold
    int steps = (projectedDist / cellSize + 0.35).floor();

    // Clamp steps to grid boundaries
    int maxSteps = size - 1;
    if (dr > 0) maxSteps = min(maxSteps, (size - 1 - _startRow!) ~/ dr);
    if (dr < 0) maxSteps = min(maxSteps, _startRow! ~/ (-dr));
    if (dc > 0) maxSteps = min(maxSteps, (size - 1 - _startCol!) ~/ dc);
    if (dc < 0) maxSteps = min(maxSteps, _startCol! ~/ (-dc));

    steps = steps.clamp(0, maxSteps);

    final newEndRow = _startRow! + steps * dr;
    final newEndCol = _startCol! + steps * dc;

    if (newEndRow != _endRow || newEndCol != _endCol) {
      _endRow = newEndRow;
      _endCol = newEndCol;

      final newSelection = <int>[];
      for (int i = 0; i <= steps; i++) {
        final cellR = _startRow! + i * dr;
        final cellC = _startCol! + i * dc;
        newSelection.add(cellR * size + cellC);
      }
      widget.game.updateSelection(newSelection);
      setState(() {});
    }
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
    final isDark = widget.game.isDarkTheme;

    return LayoutBuilder(
      builder: (ctx, cons) {
        // Guarantee board is fully visible and fits both width and height constraints
        final boardSize = min(cons.maxWidth, cons.maxHeight);
        const padding = 10.0;
        final gridAreaSize = max(0.0, boardSize - padding * 2);
        final cellSize = gridAreaSize / size;

        return Center(
          child: Container(
            width: boardSize,
            height: boardSize,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF111C33) : Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isDark ? const Color(0xFF24365D) : const Color(0xFFE2E8F0),
                width: 2.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.35 : 0.12),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            padding: const EdgeInsets.all(padding),
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (d) => _onPointerDown(d, cellSize, size),
              onPointerMove: (d) => _onPointerMove(d, cellSize, size),
              onPointerUp: _onPointerUp,
              child: CustomPaint(
                size: Size(gridAreaSize, gridAreaSize),
                painter: GridPainter(
                  puzzle: p,
                  game: widget.game,
                  isDark: isDark,
                  startRow: _startRow,
                  startCol: _startCol,
                  endRow: _endRow,
                  endCol: _endCol,
                  cellSize: cellSize,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class GridPainter extends CustomPainter {
  final Puzzle puzzle;
  final GameProvider game;
  final bool isDark;
  final int? startRow, startCol, endRow, endCol;
  final double cellSize;

  // Set of all cell indices covered by found words
  late final Set<int> _solvedCells;

  GridPainter({
    required this.puzzle,
    required this.game,
    required this.isDark,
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

    // 1. Draw tile slots for clear board structure
    final tilePaint = Paint()
      ..color = isDark
          ? const Color(0xFF1B2945).withOpacity(0.85)
          : const Color(0xFFF1F5F9)
      ..style = PaintingStyle.fill;

    final tileBorderPaint = Paint()
      ..color = isDark
          ? const Color(0xFF2A3D63).withOpacity(0.50)
          : const Color(0xFFE2E8F0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    const tilePadding = 2.0;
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
        canvas.drawRRect(rrect, tileBorderPaint);
      }
    }

    // 2. Draw Found Words (Vibrant solid-colored capsules)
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
        ..color = color.withOpacity(0.92)
        ..strokeWidth = cellSize * 0.78
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      canvas.drawLine(startOffset, endOffset, fillPaint);

      // Capsule sheen border
      final strokePaint = Paint()
        ..color = Colors.white.withOpacity(0.35)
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

      final activeColor = isDark ? const Color(0xFF00B0FF) : const Color(0xFF2563EB);

      final dragPaint = Paint()
        ..color = activeColor.withOpacity(0.82)
        ..strokeWidth = cellSize * 0.78
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      canvas.drawLine(startOffset, endOffset, dragPaint);

      final dragBorder = Paint()
        ..color = Colors.white.withOpacity(0.60)
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      canvas.drawLine(startOffset, endOffset, dragBorder);
    }

    // 4. Draw Hint Highlight (Golden yellow circle with white ring)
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
        ..strokeWidth = 2.5;
      canvas.drawCircle(center, cellSize * 0.38, hintRingPaint);
    }

    // 5. Draw Letters with Increased Size & High Contrast
    // - Dark Theme unhighlighted: PURE WHITE (Colors.white) so user can see clearly!
    // - Light Theme unhighlighted: DEEP SLATE (0xFF0F172A)
    // - Highlighted/Solved/Hint: PURE WHITE (Colors.white) with maximum boldness
    for (int r = 0; r < puzzle.size; r++) {
      for (int c = 0; c < puzzle.size; c++) {
        final idx = r * puzzle.size + c;
        final letter = puzzle.grid[idx];
        final isSolved = _solvedCells.contains(idx);
        final isSelected = game.selected.contains(idx);
        final isHint = game.highlightedHintIndex == idx;

        final bool isHighlighted = isSolved || isSelected || isHint;

        final Color textColor = isHighlighted
            ? Colors.white
            : (isDark ? Colors.white : const Color(0xFF0F172A));

        // Increased font size so letters are easily visible
        final double fontSize = cellSize * (isHighlighted ? 0.60 : 0.55);

        tp.text = TextSpan(
          text: letter,
          style: GoogleFonts.fredoka(
            fontSize: fontSize,
            color: textColor,
            fontWeight: FontWeight.w900,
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
