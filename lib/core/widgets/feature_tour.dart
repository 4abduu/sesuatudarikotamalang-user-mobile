import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class FeatureTourStep {
  final GlobalKey target;
  final String title;
  final String description;

  const FeatureTourStep({required this.target, required this.title, required this.description});
}

class FeatureTourHandle {
  OverlayEntry? _entry;
  LocalHistoryEntry? _history;

  void close() {
    final entry = _entry;
    _entry = null;
    entry?.remove();
    entry?.dispose();
    final history = _history;
    _history = null;
    history?.remove();
  }
}

FeatureTourHandle showFeatureTour(BuildContext context, List<FeatureTourStep> steps) {
  final handle = FeatureTourHandle();
  if (steps.isEmpty) return handle;
  final entry = OverlayEntry(
    builder: (_) => _FeatureTourOverlay(
      steps: steps,
      onFinished: handle.close,
    ),
  );
  handle._entry = entry;
  Overlay.of(context, rootOverlay: true).insert(entry);
  final route = ModalRoute.of(context);
  if (route != null) {
    handle._history = LocalHistoryEntry(onRemove: handle.close);
    route.addLocalHistoryEntry(handle._history!);
  }
  return handle;
}

class _FeatureTourOverlay extends StatefulWidget {
  final List<FeatureTourStep> steps;
  final VoidCallback onFinished;

  const _FeatureTourOverlay({required this.steps, required this.onFinished});

  @override
  State<_FeatureTourOverlay> createState() => _FeatureTourOverlayState();
}

class _FeatureTourOverlayState extends State<_FeatureTourOverlay> with WidgetsBindingObserver {
  int _index = 0;
  int _measurement = 0;
  Rect? _targetRect;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _locateTarget();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() => _locateTarget();

  void _locateTarget() {
    final measurement = ++_measurement;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final targetContext = widget.steps[_index].target.currentContext;
      if (targetContext == null) return;
      await Scrollable.ensureVisible(targetContext,
        alignment: 0.35, duration: const Duration(milliseconds: 250));
      if (!mounted || measurement != _measurement || !targetContext.mounted) return;
      final renderObject = targetContext.findRenderObject();
      if (renderObject is RenderBox && renderObject.hasSize) {
        final overlayBox = Overlay.of(context, rootOverlay: true).context.findRenderObject();
        final origin = renderObject.localToGlobal(Offset.zero,
          ancestor: overlayBox is RenderBox ? overlayBox : null);
        setState(() => _targetRect = origin & renderObject.size);
      }
    });
  }

  void _next() {
    if (_index == widget.steps.length - 1) {
      widget.onFinished();
      return;
    }
    setState(() {
      _index++;
      _targetRect = null;
    });
    _locateTarget();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final safeTop = padding.top + 16;
    final safeBottom = media.height - math.max(padding.bottom, keyboard) - 16;
    final rect = _targetRect ?? Rect.fromLTWH(media.width / 2 - 32, media.height / 2 - 32, 64, 64);
    final tooltipWidth = math.min(340.0, media.width - padding.horizontal - 32);
    final left = (rect.center.dx - tooltipWidth / 2)
        .clamp(padding.left + 16, media.width - padding.right - tooltipWidth - 16).toDouble();
    final below = rect.center.dy < (safeTop + safeBottom) / 2;
    final available = math.max(0.0, safeBottom - safeTop);
    final maxHeight = math.min(media.height * 0.45, available);
    // Tetap di area aman ketika target sangat tinggi atau di luar layar.
    final top = (rect.bottom + 16).clamp(safeTop, math.max(safeTop, safeBottom - maxHeight)).toDouble();
    final bottomEdge = (rect.top - 16).clamp(math.min(safeBottom, safeTop + maxHeight), safeBottom).toDouble();
    final step = widget.steps[_index];

    return Material(
      type: MaterialType.transparency,
      child: Stack(children: [
        Positioned.fill(child: CustomPaint(painter: _TourShadePainter(rect))),
        Positioned(
          left: left,
          top: below ? top : null,
          bottom: below ? null : media.height - bottomEdge,
          width: tooltipWidth,
          child: Material(
            color: AppColors.surface,
            elevation: 10,
            borderRadius: BorderRadius.circular(16),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Flexible(child: SingleChildScrollView(child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Row(children: [
                  Expanded(child: Text(step.title, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.foreground))),
                  Text('${_index + 1}/${widget.steps.length}', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                ]),
                const SizedBox(height: 8),
                Text(step.description, style: const TextStyle(fontSize: 13, color: AppColors.foreground, height: 1.35)),
                ]))),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(onPressed: _next, child: Text(_index == widget.steps.length - 1 ? 'Selesai' : 'Lanjut')),
                ),
              ]),
            ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _TourShadePainter extends CustomPainter {
  final Rect target;

  const _TourShadePainter(this.target);

  @override
  void paint(Canvas canvas, Size size) {
    final shade = Paint()..color = Colors.black.withValues(alpha: 0.68);
    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.drawRect(Offset.zero & size, shade);
    final clear = Paint()..blendMode = BlendMode.clear;
    canvas.drawRRect(RRect.fromRectAndRadius(target.inflate(8), const Radius.circular(14)), clear);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TourShadePainter oldDelegate) => oldDelegate.target != target;
}
