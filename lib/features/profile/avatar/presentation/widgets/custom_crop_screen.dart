import 'dart:io';
import 'dart:ui' as ui;

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

/// A full-screen custom crop UI that uses [DottedBorder] for the visible crop
/// guide overlay, [ImagePicker] for high-quality source images, and
/// [ImageCropper] for the actual native crop processing.
///
/// ## Usage (from a page or provider):
///
/// ```dart
/// final result = await Navigator.push<CroppedFile>(
///   context,
///   MaterialPageRoute(
///     builder: (_) => CustomCropScreen(
///       imageFile: pickedFile,
///       aspectRatio: CropAspectRatio(ratioX: 1, ratioY: 1),
///       outputMaxWidth: 1024,
///       outputMaxHeight: 1024,
///       outputQuality: 95,
///       isCircular: true,
///       toolbarTitle: 'Crop Avatar',
///     ),
///   ),
/// );
/// ```
class CustomCropScreen extends StatefulWidget {
  /// The image file to crop, picked at full phone quality.
  final XFile imageFile;

  /// Desired output aspect ratio (e.g. 1:1 for avatar, 16:9 for cover).
  final CropAspectRatio aspectRatio;

  /// Maximum output width for the cropped image in pixels.
  final double outputMaxWidth;

  /// Maximum output height for the cropped image in pixels.
  final double outputMaxHeight;

  /// JPEG quality (1-100) for the cropped output.
  final int outputQuality;

  /// Whether to show a circular (avatar) or rectangular (cover) crop guide.
  final bool isCircular;

  /// Title shown in the app bar.
  final String toolbarTitle;

  const CustomCropScreen({
    super.key,
    required this.imageFile,
    required this.aspectRatio,
    required this.outputMaxWidth,
    required this.outputMaxHeight,
    required this.outputQuality,
    this.isCircular = false,
    this.toolbarTitle = 'Crop Image',
  });

  @override
  State<CustomCropScreen> createState() => _CustomCropScreenState();
}

class _CustomCropScreenState extends State<CustomCropScreen> {
  /// Decoded full-resolution image for the manual crop fallback.
  ui.Image? _image;

  /// Native pixel size of the loaded image.
  Size _imageNativeSize = Size.zero;

  /// On-screen display size of the image.
  Size _imageDisplaySize = Size.zero;

  bool _isProcessing = false;

  /// Controller for InteractiveViewer pan/zoom.
  final TransformationController _transformController =
      TransformationController();

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  Future<void> _loadImage() async {
    try {
      final bytes = await widget.imageFile.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      if (!mounted) return;
      setState(() {
        _image = frame.image;
        _imageNativeSize = Size(
          frame.image.width.toDouble(),
          frame.image.height.toDouble(),
        );
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to load image: $e')));
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Crop logic
  // ───────────────────────────────────────────────────────────────────────────

  /// Called when the user taps "Crop" — attempts native [ImageCropper] first,
  /// then falls back to manual [dart:ui] pixel extraction.
  Future<void> _onCrop() async {
    if (_image == null || _isProcessing) return;
    setState(() => _isProcessing = true);

    // Attempt 1: native ImageCropper plugin (handles EXIF orientation,
    // efficient JPEG encoding).
    final result = await _tryNativeCrop();
    if (result != null) {
      if (mounted) Navigator.pop(context, result);
      return;
    }

    // Attempt 2: manual dart:ui crop (no native code needed).
    final manualResult = await _tryManualCrop();
    if (manualResult != null && mounted) {
      Navigator.pop(context, CroppedFile(manualResult.path));
      return;
    }

    if (mounted) {
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to crop image. Please try again.'),
        ),
      );
    }
  }

  /// Delegates to the native [ImageCropper] plugin.
  Future<CroppedFile?> _tryNativeCrop() async {
    try {
      return await ImageCropper().cropImage(
        sourcePath: widget.imageFile.path,
        aspectRatio: widget.aspectRatio,
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: widget.outputQuality,
        maxWidth: widget.outputMaxWidth.toInt(),
        maxHeight: widget.outputMaxHeight.toInt(),
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: widget.toolbarTitle,
            toolbarColor: const Color(0xFF2563EB),
            toolbarWidgetColor: Colors.white,
            backgroundColor: Colors.black,
            statusBarLight: true,
            activeControlsWidgetColor: const Color(0xFF2563EB),
            hideBottomControls: false,
            initAspectRatio:
                widget.aspectRatio.ratioX == 1 && widget.aspectRatio.ratioY == 1
                ? CropAspectRatioPreset.square
                : CropAspectRatioPreset.ratio16x9,
          ),
          IOSUiSettings(
            title: widget.toolbarTitle,
            aspectRatioLockEnabled: true,
            resetAspectRatioEnabled: false,
            aspectRatioPickerButtonHidden: true,
          ),
        ],
      );
    } catch (_) {
      return null;
    }
  }

  /// Manual crop using [dart:ui] — entirely in Dart, no native code.
  ///
  /// Calculates the portion of the original image visible within the crop
  /// guide, extracts it, and saves as PNG.
  Future<File?> _tryManualCrop() async {
    try {
      final image = _image!;
      final nativeSize = _imageNativeSize;
      final displaySize = _imageDisplaySize;

      if (displaySize.width <= 0 || displaySize.height <= 0) return null;

      // ── Guide rect in screen coordinates ──
      final viewport = MediaQuery.of(context).size;
      const double appBarHeight = kToolbarHeight;
      final bodyHeight =
          viewport.height -
          appBarHeight -
          MediaQuery.of(context).padding.top -
          MediaQuery.of(context).padding.bottom;
      final bodyWidth = viewport.width;

      const double guideFraction = 0.75;
      final double guideW = bodyWidth * guideFraction;
      final double guideH =
          guideW * widget.aspectRatio.ratioY / widget.aspectRatio.ratioX;
      final guideScreenRect = Rect.fromCenter(
        center: Offset(bodyWidth / 2, bodyHeight / 2),
        width: guideW,
        height: guideH,
      );

      // ── Map guide rect from screen → image pixel coordinates ──
      final imageLeft = (bodyWidth - displaySize.width) / 2;
      final imageTop = (bodyHeight - displaySize.height) / 2;

      final inverse = Matrix4.inverted(_transformController.value);
      final topLeft = MatrixUtils.transformPoint(
        inverse,
        Offset(
          guideScreenRect.left - imageLeft,
          guideScreenRect.top - imageTop,
        ),
      );
      final bottomRight = MatrixUtils.transformPoint(
        inverse,
        Offset(
          guideScreenRect.right - imageLeft,
          guideScreenRect.bottom - imageTop,
        ),
      );

      final scaleX = nativeSize.width / displaySize.width;
      final scaleY = nativeSize.height / displaySize.height;

      final srcX = (topLeft.dx * scaleX).round().clamp(
        0,
        nativeSize.width.toInt() - 1,
      );
      final srcY = (topLeft.dy * scaleY).round().clamp(
        0,
        nativeSize.height.toInt() - 1,
      );
      final srcW = ((bottomRight.dx - topLeft.dx) * scaleX).round().clamp(
        1,
        nativeSize.width.toInt() - srcX,
      );
      final srcH = ((bottomRight.dy - topLeft.dy) * scaleY).round().clamp(
        1,
        nativeSize.height.toInt() - srcY,
      );

      // ── Extract cropped region ──
      final outW = srcW < widget.outputMaxWidth
          ? srcW.toDouble()
          : widget.outputMaxWidth;
      final outH = srcH < widget.outputMaxHeight
          ? srcH.toDouble()
          : widget.outputMaxHeight;

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(
          srcX.toDouble(),
          srcY.toDouble(),
          srcW.toDouble(),
          srcH.toDouble(),
        ),
        Rect.fromLTWH(0, 0, outW, outH),
        Paint()..filterQuality = FilterQuality.high,
      );
      final picture = recorder.endRecording();
      final croppedImage = await picture.toImage(outW.round(), outH.round());

      // Encode as PNG (dart:ui has no built-in JPEG encoder).
      final byteData = await croppedImage.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (byteData == null) return null;

      final dir = widget.imageFile.path.substring(
        0,
        widget.imageFile.path.lastIndexOf(Platform.pathSeparator),
      );
      final outPath =
          '$dir/cropped_${DateTime.now().millisecondsSinceEpoch}.png';
      return File(outPath)..writeAsBytesSync(byteData.buffer.asUint8List());
    } catch (_) {
      return null;
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // UI
  // ───────────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: _isProcessing ? null : () => Navigator.pop(context),
        ),
        title: Text(
          widget.toolbarTitle,
          style: const TextStyle(color: Colors.white, fontSize: 17),
        ),
        actions: [
          _isProcessing
              ? const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                )
              : TextButton(
                  onPressed: _onCrop,
                  child: const Text(
                    'Crop',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
        ],
      ),
      body: _image == null
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : _buildBody(),
    );
  }

  Widget _buildBody() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewportW = constraints.maxWidth;
        final viewportH = constraints.maxHeight;
        final imageAspect = _imageNativeSize.width / _imageNativeSize.height;

        double displayW, displayH;
        if (imageAspect > viewportW / viewportH) {
          displayW = viewportW;
          displayH = viewportW / imageAspect;
        } else {
          displayH = viewportH;
          displayW = viewportH * imageAspect;
        }

        // Update display size after layout settles.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_imageDisplaySize != Size(displayW, displayH)) {
            setState(() {
              _imageDisplaySize = Size(displayW, displayH);
            });
          }
        });

        return Stack(
          children: [
            // ── Interactive image (pan / zoom) ──
            Center(
              child: InteractiveViewer(
                transformationController: _transformController,
                minScale: 0.5,
                maxScale: 4.0,
                constrained: false,
                boundaryMargin: const EdgeInsets.all(200),
                child: SizedBox(
                  width: displayW,
                  height: displayH,
                  child: RawImage(
                    image: _image,
                    width: displayW,
                    height: displayH,
                    filterQuality: FilterQuality.high,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),

            // ── Dim overlay with cutout + dotted border guide ──
            _buildGuideOverlay(
              viewportW: viewportW,
              viewportH: viewportH,
              guideFraction: 0.75,
            ),

            // ── Hint text ──
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: const Text(
                'Pinch to zoom, drag to reposition',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildGuideOverlay({
    required double viewportW,
    required double viewportH,
    required double guideFraction,
  }) {
    final guideW = viewportW * guideFraction;
    final guideH =
        guideW * widget.aspectRatio.ratioY / widget.aspectRatio.ratioX;
    final centerX = viewportW / 2;
    final centerY = viewportH / 2;
    final left = centerX - guideW / 2;
    final top = centerY - guideH / 2;

    return Stack(
      children: [
        // ── Semi-transparent dim with cutout ──
        ClipPath(
          clipper: widget.isCircular
              ? CircleCutoutClipper(
                  center: Offset(centerX, centerY),
                  radius: guideW / 2,
                )
              : RectCutoutClipper(
                  cutoutRect: Rect.fromLTWH(left, top, guideW, guideH),
                ),
          child: Container(color: Colors.black.withValues(alpha: 0.5)),
        ),

        // ── Dotted border guide (circular for avatar, rounded-rect for cover) ──
        if (widget.isCircular)
          Positioned(
            left: left - 1,
            top: top - 1,
            child: DottedBorder(
              options: CircularDottedBorderOptions(
                color: Colors.white,
                strokeWidth: 2.5,
                dashPattern: const [8, 4],
              ),
              child: SizedBox(width: guideW + 2, height: guideW + 2),
            ),
          )
        else
          Positioned(
            left: left - 1,
            top: top - 1,
            child: DottedBorder(
              options: RoundedRectDottedBorderOptions(
                radius: const Radius.circular(6),
                color: Colors.white,
                strokeWidth: 2.5,
                dashPattern: const [8, 4],
              ),
              child: SizedBox(width: guideW + 2, height: guideH + 2),
            ),
          ),

        // ── Rule-of-thirds grid inside the guide ──
        if (!widget.isCircular)
          IgnorePointer(
            child: Positioned.fill(
              child: CustomPaint(
                painter: GridPainter(
                  guideRect: Rect.fromLTWH(left, top, guideW, guideH),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Custom clippers for the dim overlay cutout
// ─────────────────────────────────────────────────────────────────────────────

/// Clips a circular hole out of a full-screen dim overlay.
class CircleCutoutClipper extends CustomClipper<Path> {
  final Offset center;
  final double radius;

  const CircleCutoutClipper({required this.center, required this.radius});

  @override
  Path getClip(Size size) {
    final outer = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final inner = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    return Path.combine(PathOperation.reverseDifference, outer, inner);
  }

  @override
  bool shouldReclip(covariant CircleCutoutClipper old) =>
      old.center != center || old.radius != radius;
}

/// Clips a rectangular hole out of a full-screen dim overlay.
class RectCutoutClipper extends CustomClipper<Path> {
  final Rect cutoutRect;

  const RectCutoutClipper({required this.cutoutRect});

  @override
  Path getClip(Size size) {
    final outer = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final inner = Path()..addRect(cutoutRect);
    return Path.combine(PathOperation.reverseDifference, outer, inner);
  }

  @override
  bool shouldReclip(covariant RectCutoutClipper old) =>
      old.cutoutRect != cutoutRect;
}

// ─────────────────────────────────────────────────────────────────────────────
/// Paints a "rule-of-thirds" grid inside the guide rectangle.
// ─────────────────────────────────────────────────────────────────────────────
class GridPainter extends CustomPainter {
  final Rect guideRect;

  const GridPainter({required this.guideRect});

  @override
  void paint(Canvas canvas, Size size) {
    if (guideRect.isEmpty) return;
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..strokeWidth = 0.5;

    final x1 = guideRect.left + guideRect.width / 3;
    final x2 = guideRect.left + guideRect.width * 2 / 3;
    final y1 = guideRect.top + guideRect.height / 3;
    final y2 = guideRect.top + guideRect.height * 2 / 3;

    canvas.drawLine(
      Offset(x1, guideRect.top),
      Offset(x1, guideRect.bottom),
      paint,
    );
    canvas.drawLine(
      Offset(x2, guideRect.top),
      Offset(x2, guideRect.bottom),
      paint,
    );
    canvas.drawLine(
      Offset(guideRect.left, y1),
      Offset(guideRect.right, y1),
      paint,
    );
    canvas.drawLine(
      Offset(guideRect.left, y2),
      Offset(guideRect.right, y2),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant GridPainter old) => old.guideRect != guideRect;
}
