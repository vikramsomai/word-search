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

class _WordGridState extends State<WordGrid> with TickerProviderStateMixin {
  int? _startRow, _startCol;
  int? _endRow, _endCol;

  // Active Drag Shimmer Pulse & Hint Pulse Animation
  late AnimationController _pulseCtrl;

  // Word Solved Celebration Particle Burst Animation
  late AnimationController _burstCtrl;
  final List<GridParticle> _particles = [];

  // Quick horizontal shake when a dragged selection doesn't match any word
  late AnimationController _shakeCtrl;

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

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _burstCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..addListener(() {
        if (mounted) setState(() {});
      });

    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _burstCtrl.dispose();
    _shakeCtrl.dispose();
    super.dispose();
  }

  /// Decaying horizontal oscillation for the invalid-selection shake.
  double get _shakeOffset {
    final t = _shakeCtrl.value;
    if (t <= 0.0 || t >= 1.0) return 0.0;
    return sin(t * pi * 6) * (1.0 - t) * 10.0;
  }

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

  void _onPointerUp(PointerUpEvent d, double cellSize) {
    final hadMultiSelection = widget.game.selected.length > 1;
    final solved = widget.game.checkSelection();

    if (solved && _startRow != null && _startCol != null && _endRow != null && _endCol != null) {
      _spawnSolveBurst(cellSize);
    } else if (!solved && hadMultiSelection) {
      _shakeCtrl.forward(from: 0.0);
    }

    _startRow = null;
    _startCol = null;
    _endRow = null;
    _endCol = null;
    setState(() {});
  }

  // Cell indices of the most recently solved word, for the staggered
  // letter-by-letter pop wave (see GridPainter).
  List<int> _justSolvedIndices = const [];

  void _spawnSolveBurst(double cellSize) {
    _particles.clear();
    final rng = Random();

    final size = widget.game.puzzle!.size;
    final dRow = (_endRow! - _startRow!).sign;
    final dCol = (_endCol! - _startCol!).sign;
    final steps = max((_endRow! - _startRow!).abs(), (_endCol! - _startCol!).abs());
    _justSolvedIndices = [
      for (int i = 0; i <= steps; i++)
        (_startRow! + dRow * i) * size + (_startCol! + dCol * i),
    ];

    final x1 = (_startCol! + 0.5) * cellSize;
    final y1 = (_startRow! + 0.5) * cellSize;
    final x2 = (_endCol! + 0.5) * cellSize;
    final y2 = (_endRow! + 0.5) * cellSize;

    const particleColors = [
      Color(0xFFFFD700), // Gold
      Color(0xFF00E676), // Emerald
      Color(0xFF00B0FF), // Cyan
      Color(0xFFFF4081), // Pink
      Color(0xFFFF9100), // Amber
      Colors.white,
    ];

    // Spawn 24 radiant sparkling particles along the solved word path
    for (int i = 0; i < 24; i++) {
      final t = rng.nextDouble();
      final originX = x1 + (x2 - x1) * t;
      final originY = y1 + (y2 - y1) * t;

      final angle = rng.nextDouble() * 2 * pi;
      final speed = 70.0 + rng.nextDouble() * 160.0;
      final vx = cos(angle) * speed;
      final vy = sin(angle) * speed;

      final color = particleColors[i % particleColors.length];
      final size = 4.0 + rng.nextDouble() * 6.0;

      _particles.add(GridParticle(
        x: originX,
        y: originY,
        vx: vx,
        vy: vy,
        color: color,
        size: size,
      ));
    }

    _burstCtrl.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.game.puzzle;
    if (p == null) return const SizedBox.shrink();
    final size = p.size;
    final isDark = widget.game.isDarkTheme;
    final palette = widget.game.activeBoardPalette;

    return LayoutBuilder(
      builder: (ctx, cons) {
        final boardSize = min(cons.maxWidth, cons.maxHeight);
        const padding = 10.0;
        final gridAreaSize = max(0.0, boardSize - padding * 2);
        final cellSize = gridAreaSize / size;

        return Center(
          child: AnimatedBuilder(
            animation: _shakeCtrl,
            builder: (context, child) => Transform.translate(
              offset: Offset(_shakeOffset, 0),
              child: child,
            ),
            child: Container(
            width: boardSize,
            height: boardSize,
            decoration: BoxDecoration(
              color: isDark ? palette.darkBoardBg : palette.lightBoardBg,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isDark ? palette.darkBorder : palette.lightBorder,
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
              onPointerUp: (d) => _onPointerUp(d, cellSize),
              child: AnimatedBuilder(
                animation: _pulseCtrl,
                builder: (context, child) {
                  return CustomPaint(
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
                      pulseProgress: _pulseCtrl.value,
                      burstProgress: _burstCtrl.value,
                      justSolvedIndices: _justSolvedIndices,
                      particles: _particles,
                    ),
                  );
                },
              ),
            ),
            ),
          ),
        );
      },
    );
  }
}

class GridParticle {
  final double x;
  final double y;
  final double vx;
  final double vy;
  final Color color;
  final double size;

  const GridParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.color,
    required this.size,
  });
}

class GridPainter extends CustomPainter {
  final Puzzle puzzle;
  final GameProvider game;
  final bool isDark;
  final int? startRow, startCol, endRow, endCol;
  final double cellSize;
  final double pulseProgress;
  final double burstProgress;
  final List<int> justSolvedIndices;
  final List<GridParticle> particles;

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
    required this.pulseProgress,
    required this.burstProgress,
    required this.justSolvedIndices,
    required this.particles,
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
    final palette = game.activeBoardPalette;
    final tilePaint = Paint()
      ..color = isDark
          ? palette.darkTileBg.withOpacity(0.88)
          : palette.lightTileBg
      ..style = PaintingStyle.fill;

    // Softened, low-contrast border so tiles read as a quiet background
    // texture and the letters are what the eye lands on.
    final tileBorderPaint = Paint()
      ..color = isDark
          ? palette.darkBorder.withOpacity(0.42)
          : palette.lightBorder.withOpacity(0.65)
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
        final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(10));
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

    // 3. Draw Active Drag Selection Capsule with Custom Swipe Trail Style
    if (startRow != null && startCol != null && endRow != null && endCol != null) {
      final startOffset = Offset(
        (startCol! + 0.5) * cellSize,
        (startRow! + 0.5) * cellSize,
      );
      final endOffset = Offset(
        (endCol! + 0.5) * cellSize,
        (endRow! + 0.5) * cellSize,
      );

      final trail = game.activeSwipeTrail;
      final activeColor = trail.primaryColor(isDark);

      // Outer animated pulse halo
      final pulseHalo = Paint()
        ..color = activeColor.withOpacity(0.18 + 0.16 * pulseProgress)
        ..strokeWidth = cellSize * (0.84 + 0.08 * pulseProgress)
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      canvas.drawLine(startOffset, endOffset, pulseHalo);

      // Main drag capsule body (supports solid, ribbon, or gradient beam)
      final dragPaint = Paint()
        ..strokeWidth = cellSize * (trail.isRibbon ? 0.68 : 0.78)
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      if (trail.isGradient && trail.secondaryColor != null && startOffset != endOffset) {
        dragPaint.shader = LinearGradient(
          colors: [activeColor.withOpacity(0.9), trail.secondaryColor!.withOpacity(0.9)],
        ).createShader(Rect.fromPoints(startOffset, endOffset));
      } else {
        dragPaint.color = activeColor.withOpacity(0.86);
      }
      canvas.drawLine(startOffset, endOffset, dragPaint);

      // Inner accent / sheen line
      final innerColor = trail.secondaryColor ?? Colors.white;
      final dragBorder = Paint()
        ..color = innerColor.withOpacity(trail.isRibbon ? 0.85 : (0.60 + 0.25 * pulseProgress))
        ..strokeWidth = trail.isRibbon ? 3.0 : 2.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      canvas.drawLine(startOffset, endOffset, dragBorder);

      // Subtle animated sparkle accents along the Sparkle Path trail
      if (trail.hasSparkles && startOffset != endOffset) {
        final sparklePaint = Paint()
          ..color = Colors.white.withOpacity(0.55 + 0.35 * pulseProgress)
          ..style = PaintingStyle.fill;
        for (int i = 0; i < 4; i++) {
          final frac = ((i + 0.5) / 4.0 + pulseProgress * 0.12) % 1.0;
          final sx = startOffset.dx + (endOffset.dx - startOffset.dx) * frac;
          final sy = startOffset.dy + (endOffset.dy - startOffset.dy) * frac;
          final r = cellSize * (0.06 + 0.03 * sin((pulseProgress + i * 0.25) * pi));
          canvas.drawCircle(Offset(sx, sy), r.abs(), sparklePaint);
        }
      }
    }

    // 4. Draw Hint Highlight (Noticeably pulsing golden target cell with expanding halo)
    if (game.highlightedHintIndex != null) {
      final hintIdx = game.highlightedHintIndex!;
      final hr = hintIdx ~/ puzzle.size;
      final hc = hintIdx % puzzle.size;
      final center = Offset((hc + 0.5) * cellSize, (hr + 0.5) * cellSize);

      // Outer animated breathing halo
      final haloRadius = cellSize * (0.38 + 0.14 * pulseProgress);
      final hintHaloPaint = Paint()
        ..color = const Color(0xFFFFD54F).withOpacity(0.20 + 0.35 * (1.0 - pulseProgress))
        ..style = PaintingStyle.fill;
      canvas.drawCircle(center, haloRadius + 6, hintHaloPaint);

      // Inner glowing target circle
      final hintCirclePaint = Paint()
        ..color = const Color(0xFFFFA000)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(center, cellSize * 0.38, hintCirclePaint);

      // Crisp white accent ring
      final hintRingPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5;
      canvas.drawCircle(center, cellSize * 0.38, hintRingPaint);
    }

    // 5. Draw Letters with Increased Size & High Contrast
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

        // Active selected letter micro-bounce
        final double bounceScale = isSelected ? (1.0 + 0.08 * pulseProgress) : 1.0;

        // Staggered pop wave across the just-solved word's letters, timed
        // off the same controller driving the particle burst.
        double popScale = 1.0;
        if (burstProgress > 0.0 && burstProgress < 1.0) {
          final wordPos = justSolvedIndices.indexOf(idx);
          if (wordPos != -1) {
            final stagger = (wordPos * 0.08).clamp(0.0, 0.6);
            final localT = ((burstProgress - stagger) / (1.0 - stagger)).clamp(0.0, 1.0);
            popScale = 1.0 + 0.45 * sin(localT * pi);
          }
        }

        final double fontSize = cellSize * (isHighlighted ? 0.60 : 0.55) * bounceScale * popScale;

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

    // 6. Draw Word Solved Celebration Particle Burst
    if (burstProgress > 0.0 && burstProgress < 1.0 && particles.isNotEmpty) {
      final opacity = (1.0 - burstProgress).clamp(0.0, 1.0);
      for (final p in particles) {
        final px = p.x + p.vx * burstProgress;
        final py = p.y + p.vy * burstProgress + 35.0 * (burstProgress * burstProgress); // Gravity
        final pRadius = p.size * (1.0 - burstProgress * 0.5);

        final pPaint = Paint()
          ..color = p.color.withOpacity(opacity)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(Offset(px, py), pRadius, pPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant GridPainter oldDelegate) {
    return true; // Continuously animated by _pulseCtrl and _burstCtrl
  }
}
