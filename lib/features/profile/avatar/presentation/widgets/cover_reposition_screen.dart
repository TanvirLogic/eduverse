import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

/// Facebook-style cover photo reposition screen.
///
/// Shows the picked image at the **exact banner aspect ratio** (full screen
/// width × [bannerHeight]), so the user sees precisely what the final cover
/// will look like. Drag vertically to reposition the focal area, then tap
/// "Done" to extract the visible portion at full resolution.
///
/// ## Why this is better than a fixed-ratio crop
///
/// The banner display is `fullWidth × 195px`, not 16:9. A fixed-ratio crop
/// forces the user to guess how `BoxFit.cover` will clip the edges. This
/// screen eliminates guessing — the visible area IS the final cover.
///
/// ## Usage (from a page):
///
/// ```dart
/// final croppedFile = await Navigator.push<CroppedFile>(
///   context,
///   MaterialPageRoute(
///     builder: (_) => CoverRepositionScreen(
///       imageFile: pickedFile,
///       bannerHeight: 195,
///     ),
///   ),
/// );
/// ```
class CoverRepositionScreen extends StatefulWidget {
  /// The image file picked at full phone quality.
  final XFile imageFile;

  /// Height of the banner in logical pixels (default: 195).
  final double bannerHeight;

  const CoverRepositionScreen({
    super.key,
    required this.imageFile,
    this.bannerHeight = 195,
  });

  @override
  State<CoverRepositionScreen> createState() => _CoverRepositionScreenState();
}

class _CoverRepositionScreenState extends State<CoverRepositionScreen> {
  ui.Image? _image;
  Size _nativeSize = Size.zero;
  Size _displaySize = Size.zero;
  bool _isProcessing = false;

  final TransformationController _transformController =
      TransformationController();

  // ── Lifecycle ────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  Future<void> _loadImage() async {
    try {
      final bytes = await widget.imageFile.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      if (!mounted) return;
      setState(() {
        _image = frame.image;
        _nativeSize = Size(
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

  // ── Crop / extraction logic ──────────────────────────────────────────────

  /// Called when the user taps "Done".
  ///
  /// Tries native [ImageCropper] first (smaller JPEG output), falls back
  /// to manual [dart:ui] extraction (PNG).
  Future<void> _onDone() async {
    if (_image == null || _isProcessing) return;
    setState(() => _isProcessing = true);

    final bannerW = MediaQuery.of(context).size.width;
    final bannerH = widget.bannerHeight;

    // Attempt 1: native ImageCropper with banner-accurate aspect ratio.
    final nativeResult = await _tryNativeCrop(bannerW, bannerH);
    if (nativeResult != null) {
      if (mounted) Navigator.pop(context, nativeResult);
      return;
    }

    // Attempt 2: manual dart:ui extraction.
    final manualResult = await _extractVisibleArea(
      bannerW: bannerW,
      bannerH: bannerH,
    );
    if (manualResult != null && mounted) {
      Navigator.pop(context, CroppedFile(manualResult.path));
      return;
    }

    if (mounted) {
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to extract. Please try again.')),
      );
    }
  }

  /// Tries the native [ImageCropper] plugin with the banner's aspect ratio.
  Future<CroppedFile?> _tryNativeCrop(double bannerW, double bannerH) async {
    try {
      // Scale the aspect ratio to integers the ImageCropper can work with.
      final factor = 100;
      final gcd = _gcd((bannerW * factor).round(), (bannerH * factor).round());

      return await ImageCropper().cropImage(
        sourcePath: widget.imageFile.path,
        aspectRatio: CropAspectRatio(
          ratioX: (bannerW * factor).round() / gcd,
          ratioY: (bannerH * factor).round() / gcd,
        ),
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: 92,
        maxWidth: 1920,
        maxHeight: (1920 * bannerH / bannerW).round(),
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Reposition Cover',
            toolbarColor: const Color(0xFF2563EB),
            toolbarWidgetColor: Colors.white,
            backgroundColor: Colors.black,
            hideBottomControls: true,
            lockAspectRatio: true,
          ),
          IOSUiSettings(
            title: 'Reposition Cover',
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

  /// Manual extraction using [dart:ui] entirely in Dart.
  ///
  /// Calculates the portion of the native image visible within the banner
  /// viewport container (accounting for the user's drag/zoom transform),
  /// extracts it, and saves as PNG.
  Future<File?> _extractVisibleArea({
    required double bannerW,
    required double bannerH,
  }) async {
    try {
      final image = _image!;
      final native = _nativeSize;
      final display = _displaySize;

      if (display.width <= 0 || display.height <= 0) return null;

      // Map viewport corners to image-display coordinates via the inverse
      // InteractiveViewer transform matrix.
      final inverse = Matrix4.inverted(_transformController.value);
      final vpTL = MatrixUtils.transformPoint(inverse, Offset.zero);
      final vpBR = MatrixUtils.transformPoint(
        inverse,
        Offset(bannerW, bannerH),
      );

      // Scale from display coordinates to native image pixels.
      final scaleX = native.width / display.width;
      final scaleY = native.height / display.height;

      final srcX = (vpTL.dx * scaleX).round().clamp(
        0,
        native.width.toInt() - 1,
      );
      final srcY = (vpTL.dy * scaleY).round().clamp(
        0,
        native.height.toInt() - 1,
      );
      final srcW = ((vpBR.dx - vpTL.dx) * scaleX).round().clamp(
        1,
        native.width.toInt() - srcX,
      );
      final srcH = ((vpBR.dy - vpTL.dy) * scaleY).round().clamp(
        1,
        native.height.toInt() - srcY,
      );

      // Output at max 1920px wide, maintaining banner aspect ratio.
      final outW = srcW < 1920 ? srcW.toDouble() : 1920.0;
      final outH = outW * bannerH / bannerW;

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
      final cropped = await picture.toImage(outW.round(), outH.round());

      final byteData = await cropped.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return null;

      final dir = widget.imageFile.path.substring(
        0,
        widget.imageFile.path.lastIndexOf(Platform.pathSeparator),
      );
      final outPath =
          '$dir/cover_repos_${DateTime.now().millisecondsSinceEpoch}.png';
      return File(outPath)..writeAsBytesSync(byteData.buffer.asUint8List());
    } catch (_) {
      return null;
    }
  }

  /// Greatest common divisor helper.
  int _gcd(int a, int b) => b == 0 ? a : _gcd(b, a % b);

  // ── UI ──────────────────────────────────────────────────────────────────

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
        title: const Text(
          'Reposition Cover Photo',
          style: TextStyle(color: Colors.white, fontSize: 17),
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
                  onPressed: _onDone,
                  child: const Text(
                    'Done',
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
        final bannerW = constraints.maxWidth;
        final bannerH = widget.bannerHeight;

        // Scale the image so its width always fills the banner width.
        // For portrait images, scale so height fills the banner instead.
        final imageAspect = _nativeSize.width / _nativeSize.height;
        double displayW = bannerW;
        double displayH = bannerW / imageAspect;
        if (displayH < bannerH) {
          displayH = bannerH;
          displayW = bannerH * imageAspect;
        }

        // Persist the display size for extraction.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_displaySize != Size(displayW, displayH)) {
            setState(() => _displaySize = Size(displayW, displayH));
          }
        });

        // Vertically center the image on first render.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_transformController.value == Matrix4.identity()) {
            final dy = (bannerH - displayH) / 2;
            _transformController.value = Matrix4.translationValues(0, dy, 0);
          }
        });

        return Column(
          children: [
            // ── Banner preview ──
            Expanded(
              child: Center(
                child: Container(
                  width: bannerW,
                  height: bannerH,
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white24, width: 1),
                  ),
                  child: InteractiveViewer(
                    transformationController: _transformController,
                    minScale: 0.8,
                    maxScale: 3.0,
                    constrained: false,
                    boundaryMargin: EdgeInsets.symmetric(
                      vertical: (displayH - bannerH).clamp(50, 2000) + 100,
                      horizontal: (displayW - bannerW).clamp(50, 2000) + 100,
                    ),
                    child: RawImage(
                      image: _image,
                      width: displayW,
                      height: displayH,
                      filterQuality: FilterQuality.high,
                    ),
                  ),
                ),
              ),
            ),
            // ── Hint ──
            const Padding(
              padding: EdgeInsets.only(bottom: 40),
              child: Text(
                'Drag to reposition your cover photo',
                style: TextStyle(color: Colors.white60, fontSize: 13),
              ),
            ),
          ],
        );
      },
    );
  }
}
