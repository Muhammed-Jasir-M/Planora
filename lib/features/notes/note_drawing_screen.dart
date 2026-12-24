import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/category_colors.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/services/note_media_service.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/shared/widgets/appbar.dart';

class _Stroke {
  _Stroke({required this.color, required this.width, required this.points});

  final Color color;
  final double width;
  final List<Offset> points;
}

/// Full-screen freehand drawing canvas that exports a PNG into local app storage.
class NoteDrawingScreen extends StatefulWidget {
  const NoteDrawingScreen({super.key});

  @override
  State<NoteDrawingScreen> createState() => _NoteDrawingScreenState();
}

class _NoteDrawingScreenState extends State<NoteDrawingScreen> {
  final GlobalKey _canvasKey = GlobalKey();
  final List<_Stroke> _strokes = <_Stroke>[];

  Color _penColor = DColors.primary;
  double _strokeWidth = 4.0;
  bool _isSaving = false;

  void _onPanStart(DragStartDetails details) {
    setState(() {
      _strokes.add(
        _Stroke(
          color: _penColor,
          width: _strokeWidth,
          points: [details.localPosition],
        ),
      );
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_strokes.isEmpty) return;
    setState(() {
      _strokes.last.points.add(details.localPosition);
    });
  }

  Future<void> _saveDrawing() async {
    if (_strokes.isEmpty || _isSaving) return;
    setState(() => _isSaving = true);
    try {
      final boundary =
          _canvasKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final path = await NoteMediaService().saveDrawingBytes(
        byteData.buffer.asUint8List(),
      );
      if (mounted) Navigator.pop(context, path);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return Scaffold(
      appBar: tabScreenAppBar(
        context,
        title: 'Drawing',
        showBackArrow: true,
        actions: [
          IconButton(
            tooltip: 'Undo stroke',
            icon: const Icon(Icons.undo_rounded),
            onPressed: _strokes.isEmpty
                ? null
                : () => setState(() => _strokes.removeLast()),
          ),
          IconButton(
            tooltip: 'Clear canvas',
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: _strokes.isEmpty ? null : () => setState(_strokes.clear),
          ),
          IconButton(
            tooltip: 'Save drawing',
            icon: const Icon(Icons.check_rounded, color: DColors.primary),
            onPressed: _strokes.isEmpty || _isSaving ? null : _saveDrawing,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(DSizes.md),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(DSizes.cardRadius),
                child: RepaintBoundary(
                  key: _canvasKey,
                  child: Container(
                    width: double.infinity,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      color: isDark ? DColors.cardDark : DColors.white,
                      borderRadius: BorderRadius.circular(DSizes.cardRadius),
                      border: Border.all(
                        color: isDark
                            ? DColors.darkBorder
                            : DColors.lightBorder,
                        width: DSizes.hairlineBorder,
                      ),
                    ),
                    child: GestureDetector(
                      onPanStart: _onPanStart,
                      onPanUpdate: _onPanUpdate,
                      child: CustomPaint(
                        painter: _DrawingPainter(strokes: _strokes),
                        size: Size.infinite,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: DSizes.md,
                vertical: DSizes.sm,
              ),
              decoration: BoxDecoration(
                color: isDark ? DColors.cardDark : DColors.cardLight,
                border: Border(
                  top: BorderSide(
                    color: isDark ? DColors.darkBorder : DColors.lightBorder,
                    width: DSizes.hairlineBorder,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: categoryColorSwatches.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: DSizes.xs),
                        itemBuilder: (context, index) {
                          final swatch = categoryColorSwatches[index];
                          final selected =
                              _penColor.toARGB32() == swatch.toARGB32();
                          return GestureDetector(
                            onTap: () => setState(() => _penColor = swatch),
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: swatch,
                                shape: BoxShape.circle,
                                border: selected
                                    ? Border.all(
                                        color: isDark
                                            ? DColors.white
                                            : DColors.black,
                                        width: 2.2,
                                      )
                                    : null,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: DSizes.sm),
                  for (final w in const [2.5, 4.5, 8.0])
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Stroke $w',
                      onPressed: () => setState(() => _strokeWidth = w),
                      icon: Container(
                        width: w * 2 + 4,
                        height: w * 2 + 4,
                        decoration: BoxDecoration(
                          color: _strokeWidth == w
                              ? _penColor
                              : (isDark
                                    ? DColors.darkInkSecondary
                                    : DColors.lightInkSecondary),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawingPainter extends CustomPainter {
  const _DrawingPainter({required this.strokes});

  final List<_Stroke> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;
      final paint = Paint()
        ..color = stroke.color
        ..strokeWidth = stroke.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      if (stroke.points.length == 1) {
        canvas.drawCircle(stroke.points.first, stroke.width / 2, paint);
        continue;
      }

      final path = Path()
        ..moveTo(stroke.points.first.dx, stroke.points.first.dy);
      for (var i = 1; i < stroke.points.length; i++) {
        path.lineTo(stroke.points[i].dx, stroke.points[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DrawingPainter oldDelegate) => true;
}
