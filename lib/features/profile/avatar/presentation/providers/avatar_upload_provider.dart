import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../global/core/services/toast_service.dart';
import '../../domain/usecases/confirm_avatar_upload_usecase.dart';
import '../../domain/usecases/get_avatar_upload_url_usecase.dart';

/// Shared provider for avatar upload across both student and mentor profiles.
///
/// Handles the complete upload flow:
/// 1. Pick image from gallery (with quality/max-dimension constraints)
/// 2. Crop the selected image to 1:1 square (high quality)
/// 3. Get presigned URL from API
/// 4. Upload bytes to S3 via HTTP PUT (streamed with progress tracking)
/// 5. Confirm upload with API
///
/// After a successful upload, callers should use [onUploadSuccess] callback
/// to update their cached profile with the new avatar URL.
class AvatarUploadProvider extends ChangeNotifier {
  final GetAvatarUploadUrlUseCase getAvatarUploadUrlUseCase;
  final ConfirmAvatarUploadUseCase confirmAvatarUploadUseCase;
  final ImagePicker _imagePicker;

  /// Timeout for the S3 upload step (default: 120 seconds).
  final Duration uploadTimeout;

  /// Maximum dimensions for the cropped output (final avatar).
  static const double _cropMaxDimension = 1024;

  /// Quality (1-100) for the final cropped avatar output.
  static const int _cropQuality = 95;

  AvatarUploadProvider({
    required this.getAvatarUploadUrlUseCase,
    required this.confirmAvatarUploadUseCase,
    ImagePicker? imagePicker,
    this.uploadTimeout = const Duration(seconds: 120),
  }) : _imagePicker = imagePicker ?? ImagePicker();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// Guards against re-entering the pick → crop → upload flow while it is
  /// already in progress. Prevents the native Android crash
  /// "IllegalStateException: Reply already submitted" in ImageCropperDelegate
  /// which occurs when startCrop is called twice before onActivityResult fires.
  bool _isCropping = false;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _uploadedAvatarUrl;
  String? get uploadedAvatarUrl => _uploadedAvatarUrl;

  /// Upload progress from 0.0 to 1.0 during the S3 upload phase.
  double _uploadProgress = 0.0;
  double get uploadProgress => _uploadProgress;

  /// Whether currently in the S3 upload phase (bytes being sent to S3).
  bool get isUploading => _isLoading && _uploadProgress > 0.0;

  /// Callback invoked when the full upload+confirm flow completes successfully.
  /// Receives the new avatar URL so the caller can update its cached profile.
  void Function(String newAvatarUrl)? onUploadSuccess;

  /// Resets loading/cropping state so the user can start a new upload.
  ///
  /// Call this when the user cancels the crop screen without cropping, so
  /// [_isCropping] (which was set by [pickImage]) is cleared and the next
  /// upload attempt is not falsely blocked.
  void resetState() {
    _isLoading = false;
    _isCropping = false;
    _uploadProgress = 0.0;
    _errorMessage = null;
    notifyListeners();
  }

  /// Pick an image from gallery at full phone quality (no downsampling).
  ///
  /// Returns the picked [XFile], or `null` if the user cancels.
  /// Sets [_isCropping] to prevent re-entry.
  ///
  /// Call this from the UI layer, then navigate to [CustomCropScreen]
  /// to let the user crop, and finally call [uploadAvatarFromFile] with
  /// the cropped result.
  Future<XFile?> pickImage() async {
    if (_isCropping || _isLoading) {
      ToastService.showInfo('Upload already in progress');
      return null;
    }

    _isCropping = true;
    notifyListeners();

    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        // Cap at 4096px on the longest side to avoid OOM on low-end devices
        // when loading into dart:ui.Image via instantiateImageCodec.  4096px
        // still provides excellent quality for profile avatars.
        maxWidth: 4096,
        maxHeight: 4096,
      );
      if (pickedFile == null) {
        _isCropping = false;
        notifyListeners();
      }
      return pickedFile;
    } catch (e) {
      _isCropping = false;
      notifyListeners();
      ToastService.showError('Failed to open gallery. Please try again.');
      return null;
    }
  }

  /// Upload a pre-cropped [XFile] (e.g. from [CustomCropScreen]).
  ///
  /// This is the second step: after the user crops in the custom crop UI,
  /// pass the result here to complete the upload pipeline.
  Future<void> uploadAvatarFromFile(XFile file) async {
    _isCropping = false;
    _isLoading = true;
    _errorMessage = null;
    _uploadedAvatarUrl = null;
    _uploadProgress = 0.0;
    notifyListeners();

    try {
      await _uploadFile(file);
    } catch (e) {
      _isLoading = false;
      _uploadProgress = 0.0;
      _errorMessage = e.toString();
      ToastService.showError('Failed to upload avatar. Please try again.');
      notifyListeners();
    }
  }

  /// Pick an image from gallery → crop → start the full upload flow.
  ///
  /// This is the main entry point called when the user selects "Upload Photo"
  /// from the avatar options bottom sheet.
  ///
  /// Guards against re-entry: if this method or the crop activity is already
  /// in progress, subsequent calls are silently ignored to prevent the native
  /// Android crash "IllegalStateException: Reply already submitted" in the
  /// image_cropper plugin's ImageCropperDelegate.
  Future<void> uploadAvatarFromGallery() async {
    // ── Re-entry guard: prevent double-tap from triggering a second crop ──
    if (_isCropping || _isLoading) {
      ToastService.showInfo('Upload already in progress');
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    _uploadedAvatarUrl = null;
    _uploadProgress = 0.0;
    notifyListeners();

    try {
      // ── Step 1 & 2: Pick image from gallery, then crop ──
      final XFile? croppedFile = await _pickAndCropImage();

      if (croppedFile == null) {
        _isLoading = false;
        notifyListeners();
        return;
      }

      await _uploadFile(croppedFile);
    } catch (e) {
      _isLoading = false;
      _uploadProgress = 0.0;
      _errorMessage = e.toString();
      ToastService.showError('Failed to upload avatar. Please try again.');
      notifyListeners();
    }
  }

  /// Picks an image from the gallery and crops it to a square aspect ratio.
  ///
  /// Returns `null` if the user cancels either the picker or the cropper.
  ///
  /// Uses constrained max dimensions and high quality to ensure:
  /// - No OOM crashes from massive camera images
  /// - Best possible quality in the final cropped output
  Future<XFile?> _pickAndCropImage() async {
    // ── Step 1: Pick from gallery at full phone quality ──
    final XFile? pickedFile;
    try {
      pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 4096,
        maxHeight: 4096,
      );
    } catch (e) {
      ToastService.showError('Failed to open gallery. Please try again.');
      return null;
    }

    if (pickedFile == null) return null;

    // ── Step 2: Crop the picked image to 1:1 square ──
    // Set the re-entry guard before starting the native crop activity.
    // This prevents double-tap from calling startCrop twice, which would
    // cause the native crash "IllegalStateException: Reply already submitted"
    // in ImageCropperDelegate.onActivityResult.
    _isCropping = true;
    notifyListeners();

    try {
      final CroppedFile? croppedFile = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: _cropQuality,
        maxWidth: _cropMaxDimension.toInt(),
        maxHeight: _cropMaxDimension.toInt(),
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Avatar',
            toolbarColor: const Color(0xFF2563EB),
            toolbarWidgetColor: Colors.white,
            backgroundColor: Colors.black,
            statusBarLight: true,
            activeControlsWidgetColor: const Color(0xFF2563EB),
            hideBottomControls: false,
            initAspectRatio: CropAspectRatioPreset.square,
          ),
          IOSUiSettings(
            title: 'Crop Avatar',
            aspectRatioLockEnabled: true,
            resetAspectRatioEnabled: false,
            aspectRatioPickerButtonHidden: true,
          ),
        ],
      );

      if (croppedFile == null) {
        _isCropping = false;
        notifyListeners();
        return null;
      }

      _isCropping = false;
      notifyListeners();
      return XFile(croppedFile.path);
    } catch (e) {
      _isCropping = false;
      notifyListeners();
      ToastService.showError('Failed to crop image. Please try again.');
      return null;
    }
  }

  /// Runs the upload pipeline for a given [file]: read bytes → presigned URL
  /// → S3 upload → confirm.
  Future<void> _uploadFile(XFile file) async {
    final bytes = await file.readAsBytes();
    final filename = file.name;
    final contentType = _inferContentType(filename);

    // ── Step 3: Get presigned URL ──
    final uploadResult = await getAvatarUploadUrlUseCase(
      GetAvatarUploadUrlParams(filename: filename, contentType: contentType),
    );

    await uploadResult.fold(
      (failure) async {
        _isLoading = false;
        _errorMessage = failure.message;
        ToastService.showError(failure.message);
        notifyListeners();
      },
      (data) async {
        final uploadUrl = data['uploadUrl'] as String;
        final fileUrl = data['fileUrl'] as String;

        // ── Step 4: Stream upload to presigned S3 URL with progress ──
        try {
          await _streamUpload(
            url: uploadUrl,
            bytes: bytes,
            contentType: contentType,
          );
        } catch (e) {
          _isLoading = false;
          _uploadProgress = 0.0;
          _errorMessage = 'Failed to upload image to storage';
          ToastService.showError('Failed to upload image to storage');
          notifyListeners();
          return;
        }

        // ── Step 5: Confirm upload with API ──
        final confirmResult = await confirmAvatarUploadUseCase(
          ConfirmAvatarUploadParams(fileUrl: fileUrl),
        );

        confirmResult.fold(
          (failure) {
            _isLoading = false;
            _uploadProgress = 0.0;
            _errorMessage = failure.message;
            ToastService.showError(failure.message);
            notifyListeners();
          },
          (_) {
            _isLoading = false;
            _uploadProgress = 0.0;
            _uploadedAvatarUrl = fileUrl;
            onUploadSuccess?.call(fileUrl);
            ToastService.showSuccess('Avatar updated successfully');
            notifyListeners();
          },
        );
      },
    );
  }

  /// Streams [bytes] to [url] via chunked HTTP PUT, reporting progress.
  ///
  /// Uses 64KB chunks (up from 8KB) for faster uploads on good connections,
  /// with a configurable [uploadTimeout] to prevent hanging on slow networks.
  Future<void> _streamUpload({
    required String url,
    required List<int> bytes,
    required String contentType,
  }) async {
    final totalBytes = bytes.length;
    const chunkSize = 65536; // 64KB — much faster than 8KB for S3 uploads

    final request = http.StreamedRequest('PUT', Uri.parse(url));
    request.headers['Content-Type'] = contentType;
    request.contentLength = totalBytes;

    final responseFuture = request.send().timeout(uploadTimeout);

    int offset = 0;
    while (offset < totalBytes) {
      final end = (offset + chunkSize).clamp(0, totalBytes);
      request.sink.add(bytes.sublist(offset, end));
      offset = end;
      _uploadProgress = offset / totalBytes;
      notifyListeners();
      // Small yield to keep UI responsive during large uploads
      await Future.delayed(const Duration(milliseconds: 8));
    }
    await request.sink.close();

    final streamedResponse = await responseFuture;
    if (streamedResponse.statusCode != 200) {
      throw HttpException(
        'S3 upload failed with status ${streamedResponse.statusCode}',
        uri: Uri.parse(url),
      );
    }
  }

  /// Infers the MIME content type from a filename extension.
  String _inferContentType(String filename) {
    final ext = filename.split('.').last.toLowerCase();
    switch (ext) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }
}
