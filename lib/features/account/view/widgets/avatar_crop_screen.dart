import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_colors.dart';

/// Halaman layar penuh untuk memotong foto profil menjadi persegi 1:1
/// (ditampilkan bundar). Diameter bingkai diukur dari layar sungguhan, jadi
/// yang terlihat di pratinjau sama persis dengan yang disimpan.
///
/// Mengembalikan [XFile] PNG 512x512 lewat `Navigator.pop`, atau null bila
/// dibatalkan.
class AvatarCropScreen extends StatefulWidget {
  const AvatarCropScreen({super.key, required this.source});

  final XFile source;

  @override
  State<AvatarCropScreen> createState() => _AvatarCropScreenState();
}

class _AvatarCropScreenState extends State<AvatarCropScreen> {
  static const double _maxZoom = 4;
  static const int _outputSize = 512;

  ui.Image? _image;
  bool _loading = true;
  bool _exporting = false;
  double _zoom = 1;
  double _zoomAtGestureStart = 1;
  // Pergeseran pusat foto dari pusat bingkai, dalam piksel logis.
  Offset _offset = Offset.zero;
  // Diameter bingkai bundar; diisi dari ukuran layar saat build.
  double _viewport = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final bytes = await widget.source.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      codec.dispose();
      if (!mounted) {
        frame.image.dispose();
        return;
      }
      setState(() {
        _image = frame.image;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Skala dasar: sisi terpendek foto tepat memenuhi bingkai.
  double _baseScale(ui.Image image) {
    final shortSide = image.width < image.height ? image.width : image.height;
    return _viewport / shortSide;
  }

  // Foto tidak boleh bergeser sampai ada bagian kosong di dalam bingkai.
  Offset _clamp(Offset value, ui.Image image, double zoom) {
    final scale = _baseScale(image) * zoom;
    final maxX = math.max(0.0, (image.width * scale - _viewport) / 2);
    final maxY = math.max(0.0, (image.height * scale - _viewport) / 2);
    return Offset(
      value.dx.clamp(-maxX, maxX).toDouble(),
      value.dy.clamp(-maxY, maxY).toDouble(),
    );
  }

  void _onScaleStart(ScaleStartDetails details) {
    _zoomAtGestureStart = _zoom;
  }

  void _onScaleUpdate(ScaleUpdateDetails details, ui.Image image) {
    final newZoom =
        (_zoomAtGestureStart * details.scale).clamp(1.0, _maxZoom).toDouble();
    final ratio = newZoom / _zoom;
    setState(() {
      _offset = _clamp(_offset * ratio + details.focalPointDelta, image, newZoom);
      _zoom = newZoom;
    });
  }

  void _setZoom(double value, ui.Image image) {
    setState(() {
      _offset = _clamp(_offset * (value / _zoom), image, value);
      _zoom = value;
    });
  }

  void _reset() {
    setState(() {
      _zoom = 1;
      _offset = Offset.zero;
    });
  }

  Future<void> _confirm() async {
    final image = _image;
    if (image == null || _viewport <= 0 || _exporting) return;
    setState(() => _exporting = true);
    try {
      final scale = _baseScale(image) * _zoom;
      final offset = _clamp(_offset, image, _zoom);
      final renderedWidth = image.width * scale;
      final renderedHeight = image.height * scale;
      final cropSize = _viewport / scale;
      final left = ((renderedWidth - _viewport) / 2 - offset.dx) / scale;
      final top = ((renderedHeight - _viewport) / 2 - offset.dy) / scale;
      final maxLeft = math.max(0.0, image.width - cropSize);
      final maxTop = math.max(0.0, image.height - cropSize);
      final source = Rect.fromLTWH(
        left.clamp(0.0, maxLeft).toDouble(),
        top.clamp(0.0, maxTop).toDouble(),
        cropSize,
        cropSize,
      );
      final target = Rect.fromLTWH(
        0,
        0,
        _outputSize.toDouble(),
        _outputSize.toDouble(),
      );

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawImageRect(
        image,
        source,
        target,
        Paint()..filterQuality = FilterQuality.high,
      );
      final picture = recorder.endRecording();
      final output = await picture.toImage(_outputSize, _outputSize);
      final data = await output.toByteData(format: ui.ImageByteFormat.png);
      output.dispose();
      picture.dispose();
      if (!mounted) return;
      if (data == null) {
        _failExport();
        return;
      }
      Navigator.pop(
        context,
        XFile.fromData(
          data.buffer.asUint8List(),
          name: 'foto-profil.png',
          mimeType: 'image/png',
        ),
      );
    } catch (_) {
      if (mounted) _failExport();
    }
  }

  void _failExport() {
    setState(() => _exporting = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Foto belum bisa diproses. Coba lagi.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.foreground,
      appBar: AppBar(
        backgroundColor: AppColors.foreground,
        foregroundColor: AppColors.onPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Batal',
          onPressed: _exporting ? null : () => Navigator.pop(context),
        ),
        title: Text(
          'Atur foto profil',
          style: GoogleFonts.baloo2(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.onPrimary,
          ),
        ),
      ),
      body: SafeArea(top: false, child: _buildBody(context)),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.onPrimary),
      );
    }
    final image = _image;
    if (image == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Foto tidak dapat dibaca.',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: AppColors.onPrimary,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.pop(context),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.onPrimary,
                  foregroundColor: AppColors.primary,
                  minimumSize: const Size(0, 48),
                ),
                child: const Text('Kembali'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              _viewport = math.max(
                0.0,
                math.min(
                  math.min(constraints.maxWidth - 48, constraints.maxHeight - 32),
                  420.0,
                ),
              );
              final offset = _clamp(_offset, image, _zoom);
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onScaleStart: _onScaleStart,
                onScaleUpdate: (details) => _onScaleUpdate(details, image),
                onDoubleTap: _reset,
                child: SizedBox(
                  width: constraints.maxWidth,
                  height: constraints.maxHeight,
                  child: CustomPaint(
                    painter: _CropPainter(
                      image: image,
                      scale: _baseScale(image) * _zoom,
                      offset: offset,
                      viewport: _viewport,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        _buildControls(context, image),
      ],
    );
  }

  Widget _buildControls(BuildContext context, ui.Image image) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.zoom_out, size: 20, color: AppColors.onPrimary),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppColors.onPrimary,
                    inactiveTrackColor:
                        AppColors.onPrimary.withValues(alpha: 0.3),
                    thumbColor: AppColors.onPrimary,
                    overlayColor: AppColors.onPrimary.withValues(alpha: 0.15),
                  ),
                  child: Slider(
                    value: _zoom,
                    min: 1,
                    max: _maxZoom,
                    semanticFormatterCallback: (value) =>
                        'Zoom ${(value * 100).round()} persen',
                    onChanged:
                        _exporting ? null : (value) => _setZoom(value, image),
                  ),
                ),
              ),
              const Icon(Icons.zoom_in, size: 20, color: AppColors.onPrimary),
            ],
          ),
          Text(
            'Cubit untuk zoom, geser untuk memilih bagian foto.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.onPrimary.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _exporting ? null : _reset,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.onPrimary,
                    side: BorderSide(
                      color: AppColors.onPrimary.withValues(alpha: 0.6),
                    ),
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: GoogleFonts.baloo2(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: const Text('Atur ulang'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _exporting ? null : _confirm,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.onPrimary,
                    foregroundColor: AppColors.primary,
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: GoogleFonts.baloo2(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: _exporting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        )
                      : const Text('Pakai foto'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CropPainter extends CustomPainter {
  const _CropPainter({
    required this.image,
    required this.scale,
    required this.offset,
    required this.viewport,
  });

  final ui.Image image;
  final double scale;
  final Offset offset;
  final double viewport;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final center = size.center(Offset.zero);
    final rendered = Size(image.width * scale, image.height * scale);
    final topLeft =
        center - Offset(rendered.width / 2, rendered.height / 2) + offset;
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      topLeft & rendered,
      Paint()..filterQuality = FilterQuality.high,
    );

    // Gelapkan area di luar bingkai bundar.
    final circle = Rect.fromCircle(center: center, radius: viewport / 2);
    final dim = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addOval(circle);
    canvas.drawPath(
      dim,
      Paint()..color = AppColors.foreground.withValues(alpha: 0.62),
    );
    canvas.drawOval(
      circle,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = AppColors.onPrimary.withValues(alpha: 0.9),
    );
  }

  @override
  bool shouldRepaint(covariant _CropPainter oldDelegate) =>
      oldDelegate.image != image ||
      oldDelegate.scale != scale ||
      oldDelegate.offset != offset ||
      oldDelegate.viewport != viewport;
}
