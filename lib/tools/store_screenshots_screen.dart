import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';

/// Internal dev tool (never shown to players) that renders 5 polished Play
/// Store marketing slides and exports each as an exact 1080x1920 PNG via
/// RepaintBoundary capture. Reachable only in debug builds.
///
/// Each slide is built at a fixed logical size of [_slideW] x [_slideH]
/// (360x640, a 9:16 ratio). Capturing that boundary at pixelRatio 3.0
/// yields exactly 1080x1920 pixels regardless of how it's scaled for
/// on-screen preview.
const double _slideW = 360;
const double _slideH = 640;
const double _exportPixelRatio = 3.0; // 360*3=1080, 640*3=1920

class StoreScreenshotsScreen extends StatefulWidget {
  const StoreScreenshotsScreen({super.key});

  @override
  State<StoreScreenshotsScreen> createState() => _StoreScreenshotsScreenState();
}

class _StoreScreenshotsScreenState extends State<StoreScreenshotsScreen> {
  final GlobalKey _boundaryKey = GlobalKey();

  late final List<_MarketingSlide> _slides = [
    _slide1(),
    _slide2(),
    _slide3(),
    _slide4(),
    _slide5(),
  ];

  int _currentIndex = 0;
  bool _showOverlay = true;
  bool _isExporting = false;
  List<String> _exportedPaths = [];
  String? _exportError;

  void _goTo(int delta) {
    setState(() {
      _currentIndex = (_currentIndex + delta + _slides.length) % _slides.length;
    });
  }

  Future<Directory> _resolveExportDir() async {
    Directory base;
    try {
      base = await getExternalStorageDirectory() ?? await getApplicationDocumentsDirectory();
    } catch (_) {
      base = await getApplicationDocumentsDirectory();
    }
    final out = Directory('${base.path}/store_screenshots');
    if (!await out.exists()) {
      await out.create(recursive: true);
    }
    return out;
  }

  Future<String?> _captureCurrentSlide(int slideNumber) async {
    final boundary = _boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;

    final image = await boundary.toImage(pixelRatio: _exportPixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (byteData == null) return null;

    final dir = await _resolveExportDir();
    final file = File('${dir.path}/store_shot_$slideNumber.png');
    await file.writeAsBytes(byteData.buffer.asUint8List());
    return file.path;
  }

  Future<void> _exportAll() async {
    if (_isExporting) return;
    setState(() {
      _isExporting = true;
      _exportedPaths = [];
      _exportError = null;
    });

    final originalIndex = _currentIndex;
    final originalOverlay = _showOverlay;
    final paths = <String>[];

    try {
      // Marketing exports always render with the overlay on, regardless of
      // whatever the preview toggle was set to.
      setState(() => _showOverlay = true);

      for (int i = 0; i < _slides.length; i++) {
        setState(() => _currentIndex = i);
        // Let the new slide build, lay out, and paint before capturing it.
        await WidgetsBinding.instance.endOfFrame;
        await Future.delayed(const Duration(milliseconds: 120));

        final path = await _captureCurrentSlide(i + 1);
        if (path != null) paths.add(path);
      }
    } catch (e) {
      _exportError = 'Export failed: $e';
    } finally {
      if (mounted) {
        setState(() {
          _currentIndex = originalIndex;
          _showOverlay = originalOverlay;
          _isExporting = false;
          _exportedPaths = paths;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_currentIndex];

    return Scaffold(
      backgroundColor: const Color(0xFF0B0D12),
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 16, 4),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white70),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Text(
                      'Store Screenshot Studio',
                      style: GoogleFonts.fredoka(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Text(
                    'Overlay',
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      color: Colors.white54,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Switch(
                    value: _showOverlay,
                    onChanged: (v) => setState(() => _showOverlay = v),
                    activeColor: const Color(0xFFFEA619),
                  ),
                ],
              ),
            ),

            // ── Live preview (scaled to fit; capture always renders at
            // the true 360x640 logical size regardless of this scaling) ──
            Expanded(
              child: Center(
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: RepaintBoundary(
                    key: _boundaryKey,
                    child: _SlideCanvas(slide: slide, showOverlay: _showOverlay),
                  ),
                ),
              ),
            ),

            // ── Carousel controls ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded, color: Colors.white, size: 30),
                    onPressed: () => _goTo(-1),
                  ),
                  Expanded(
                    child: Text(
                      'Slide ${_currentIndex + 1} / ${_slides.length}  ·  ${slide.headline}',
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.nunito(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 30),
                    onPressed: () => _goTo(1),
                  ),
                ],
              ),
            ),

            // ── Export ──
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isExporting ? null : _exportAll,
                  icon: _isExporting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                        )
                      : const Icon(Icons.file_download_rounded, color: Colors.white),
                  label: Text(
                    _isExporting ? 'Exporting...' : 'Export All 5 PNGs',
                    style: GoogleFonts.fredoka(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFEA619),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
            ),

            if (_exportError != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Text(
                  _exportError!,
                  style: const TextStyle(color: Color(0xFFEF4444), fontSize: 12),
                ),
              ),

            if (_exportedPaths.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withOpacity(0.12),
                    border: Border.all(color: const Color(0xFF10B981).withOpacity(0.4)),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Saved ${_exportedPaths.length} PNG(s):',
                        style: const TextStyle(
                          color: Color(0xFF10B981),
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      for (final p in _exportedPaths)
                        SelectableText(p, style: const TextStyle(color: Colors.white70, fontSize: 11)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Slide data model ──

class _MarketingSlide {
  final String headline;
  final String subhook;
  final Widget Function() sceneBuilder;

  const _MarketingSlide({
    required this.headline,
    required this.subhook,
    required this.sceneBuilder,
  });
}

// ── Shared slide frame: headline, sub-hook badge, tilted phone-framed scene ──

class _SlideCanvas extends StatelessWidget {
  final _MarketingSlide slide;
  final bool showOverlay;

  const _SlideCanvas({required this.slide, required this.showOverlay});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _slideW,
      height: _slideH,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF15181E), Color(0xFF232833)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(26, 46, 26, 34),
      child: Column(
        children: [
          if (showOverlay) ...[
            Text(
              slide.headline,
              textAlign: TextAlign.center,
              style: GoogleFonts.fredoka(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                height: 1.05,
                shadows: [
                  Shadow(color: Colors.black.withOpacity(0.55), blurRadius: 12, offset: const Offset(0, 4)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFFFEA619).withOpacity(0.14),
                border: Border.all(color: const Color(0xFFFEA619), width: 1.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                slide.subhook.toUpperCase(),
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFFFEA619),
                  letterSpacing: 0.6,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ] else
            const SizedBox(height: 18),
          Expanded(
            child: Center(
              child: Transform.rotate(
                angle: -0.035,
                child: _PhoneFrame(child: slide.sceneBuilder()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhoneFrame extends StatelessWidget {
  final Widget child;
  const _PhoneFrame({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      height: 400,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF0B0E13),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.5),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.55), blurRadius: 30, offset: const Offset(0, 16)),
          BoxShadow(color: const Color(0xFFFEA619).withOpacity(0.12), blurRadius: 40, spreadRadius: -6),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: child,
      ),
    );
  }
}

// ── Reusable scene pieces, styled to match the real app's palette ──

Widget _miniGrid({required String highlightWord}) {
  const size = 6;
  final letters = List.generate(size * size, (i) => String.fromCharCode(65 + (i * 7) % 26));
  const midRow = size ~/ 2;
  for (int i = 0; i < highlightWord.length && i < size; i++) {
    letters[midRow * size + i] = highlightWord[i];
  }

  return AspectRatio(
    aspectRatio: 1,
    child: Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0xFF111C33),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF24365D), width: 1.5),
      ),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: size),
        itemCount: letters.length,
        itemBuilder: (context, i) {
          final row = i ~/ size;
          final col = i % size;
          final isHighlight = row == midRow && col < highlightWord.length;
          return Container(
            margin: const EdgeInsets.all(1.5),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isHighlight ? const Color(0xFFFFA000) : const Color(0xFF1B2945),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              letters[i],
              style: GoogleFonts.fredoka(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white),
            ),
          );
        },
      ),
    ),
  );
}

Widget _wordChip(String text, {required bool found, bool glow = false}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: found ? const Color(0xFF00C853).withOpacity(0.9) : const Color(0xFFFFA000),
      borderRadius: BorderRadius.circular(8),
      boxShadow: glow
          ? [BoxShadow(color: const Color(0xFFFFA000).withOpacity(0.7), blurRadius: 14, spreadRadius: 1)]
          : null,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (found) const Padding(
          padding: EdgeInsets.only(right: 2),
          child: Icon(Icons.check_rounded, size: 10, color: Colors.white),
        ),
        Text(
          text,
          style: GoogleFonts.fredoka(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            decoration: found ? TextDecoration.lineThrough : null,
          ),
        ),
      ],
    ),
  );
}

Widget _calloutRow(IconData icon, Color color, String title, String desc) {
  return Row(
    children: [
      Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [BoxShadow(color: color.withOpacity(0.45), blurRadius: 10, offset: const Offset(0, 3))],
        ),
        alignment: Alignment.center,
        child: Icon(icon, color: Colors.white, size: 19),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: GoogleFonts.fredoka(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
            Text(desc, style: GoogleFonts.nunito(fontSize: 9.5, color: Colors.white54)),
          ],
        ),
      ),
    ],
  );
}

Widget _stageNode(int n, String emoji, Color color, bool milestone) {
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: milestone ? color : color.withOpacity(0.85),
          border: Border.all(
            color: milestone ? const Color(0xFFFFA000) : Colors.white24,
            width: milestone ? 2.5 : 1.5,
          ),
          boxShadow: milestone
              ? [BoxShadow(color: const Color(0xFFFFA000).withOpacity(0.6), blurRadius: 12, spreadRadius: 1)]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(emoji, style: const TextStyle(fontSize: 18)),
      ),
      const SizedBox(height: 4),
      Text('$n', style: GoogleFonts.fredoka(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white70)),
    ],
  );
}

// ── The 5 slides ──
// Content reflects what Word Search actually does: find hidden words in a
// letter grid, Riddle Mode clues, hints/extra-words/coins, 100 themed
// stages with milestone crowns every 10th stage, and fully offline play.

_MarketingSlide _slide1() => _MarketingSlide(
      headline: 'ONE WORD LEFT!',
      subhook: 'Can you spot the last word?',
      sceneBuilder: () => Container(
        color: const Color(0xFF0F172A),
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                for (final w in const ['BREAD', 'OVEN', 'SUGAR', 'CREAM', 'MUFFIN'])
                  _wordChip(w, found: true),
                _wordChip('BAKER', found: false, glow: true),
              ],
            ),
            const SizedBox(height: 14),
            Expanded(child: Center(child: _miniGrid(highlightWord: 'BAKER'))),
          ],
        ),
      ),
    );

_MarketingSlide _slide2() => _MarketingSlide(
      headline: 'GUESS BY THE CLUE',
      subhook: 'Riddle Mode turns clues into words',
      sceneBuilder: () => Container(
        color: const Color(0xFF0F172A),
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF8B5CF6).withOpacity(0.18),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF8B5CF6).withOpacity(0.5)),
              ),
              child: Text(
                'RIDDLE MODE',
                style: GoogleFonts.fredoka(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFA78BFA),
                  letterSpacing: 0.6,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF334155)),
              ),
              child: Text(
                '"Rises warm, sliced for toast"',
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.white70),
              ),
            ),
            const SizedBox(height: 10),
            const Icon(Icons.south_rounded, color: Colors.white38, size: 20),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF00C853),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: const Color(0xFF00C853).withOpacity(0.5), blurRadius: 16)],
              ),
              child: Text(
                'BREAD',
                style: GoogleFonts.fredoka(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 1.2),
              ),
            ),
          ],
        ),
      ),
    );

_MarketingSlide _slide3() => _MarketingSlide(
      headline: 'STUCK? GRAB A HINT',
      subhook: 'Hints • Extra Words • Daily Coins',
      sceneBuilder: () => Container(
        color: const Color(0xFF0F172A),
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _calloutRow(Icons.lightbulb_rounded, const Color(0xFFFFA000), 'Hint', 'Reveal a letter instantly'),
            _calloutRow(Icons.menu_book_rounded, const Color(0xFFFF7A00), 'Extra Words', 'Find bonus words for coins'),
            _calloutRow(Icons.paid_rounded, const Color(0xFFFFC107), 'Daily Coins', 'Come back every day'),
          ],
        ),
      ),
    );

_MarketingSlide _slide4() => _MarketingSlide(
      headline: '100 STAGES TO CONQUER',
      subhook: 'Earn coins • Unlock milestone stars',
      sceneBuilder: () => Container(
        color: const Color(0xFF0F172A),
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _stageNode(8, '⚡', const Color(0xFF0097A7), false),
                _stageNode(9, '🍬', const Color(0xFFC2185B), false),
                _stageNode(10, '💎', const Color(0xFF1E88E5), true),
                _stageNode(11, '☕', const Color(0xFF6D4C41), false),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFFFFA000).withOpacity(0.18),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFFA000)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.workspace_premium_rounded, color: Color(0xFFFFA000), size: 14),
                  const SizedBox(width: 6),
                  Text(
                    'MILESTONE STAGE',
                    style: GoogleFonts.fredoka(fontSize: 10, fontWeight: FontWeight.w800, color: const Color(0xFFFFA000)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

_MarketingSlide _slide5() => _MarketingSlide(
      headline: 'PLAY OFFLINE ANYWHERE',
      subhook: 'Fast, smooth & zero lag',
      sceneBuilder: () => Container(
        color: const Color(0xFF0F172A),
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(child: Center(child: _miniGrid(highlightWord: 'OCEAN'))),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF00C853).withOpacity(0.16),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF00C853)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.wifi_off_rounded, color: Color(0xFF00C853), size: 15),
                  const SizedBox(width: 6),
                  Text(
                    'OFFLINE READY',
                    style: GoogleFonts.fredoka(fontSize: 11, fontWeight: FontWeight.w800, color: const Color(0xFF00C853)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
