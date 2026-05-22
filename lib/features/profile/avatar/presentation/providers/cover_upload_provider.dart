import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../../../../global/core/services/toast_service.dart';
import '../../domain/usecases/confirm_cover_upload_usecase.dart';
import '../../domain/usecases/get_cover_upload_url_usecase.dart';

/// Provider for cover photo upload on the mentor profile page.
///
/// Handles the complete upload flow:
/// 1. Pick image from gallery (larger dimensions suitable for cover)
/// 2. Get presigned URL from API
/// 3. Upload bytes to S3 via HTTP PUT (streamed with progress tracking)
/// 4. Confirm upload with API
///
/// After a successful upload, callers should use [onUploadSuccess] callback
/// to update their cached profile with the new cover URL.
class CoverUploadProvider extends ChangeNotifier {
  final GetCoverUploadUrlUseCase getCoverUploadUrlUseCase;
  final ConfirmCoverUploadUseCase confirmCoverUploadUseCase;
  final ImagePicker _imagePicker;

  CoverUploadProvider({
    required this.getCoverUploadUrlUseCase,
    required this.confirmCoverUploadUseCase,
    ImagePicker? imagePicker,
  }) : _imagePicker = imagePicker ?? ImagePicker();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _uploadedCoverUrl;
  String? get uploadedCoverUrl => _uploadedCoverUrl;

  /// Upload progress from 0.0 to 1.0 during the S3 upload phase.
  double _uploadProgress = 0.0;
  double get uploadProgress => _uploadProgress;

  /// Whether currently in the S3 upload phase (bytes being sent to S3).
  bool get isUploading => _isLoading && _uploadProgress > 0.0;

  /// Callback invoked when the full upload+confirm flow completes successfully.
  /// Receives the new cover URL so the caller can update its cached profile.
  void Function(String newCoverUrl)? onUploadSuccess;

  /// Full upload flow: pick image → get presigned URL → upload to S3 → confirm.
  Future<void> uploadCoverFromGallery() async {
    _isLoading = true;
    _errorMessage = null;
    _uploadedCoverUrl = null;
    _uploadProgress = 0.0;
    notifyListeners();

    try {
      // ── Step 1: Pick image from gallery (larger for cover) ──
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 400,
        imageQuality: 85,
      );

      if (pickedFile == null) {
        _isLoading = false;
        notifyListeners();
        return;
      }

      final bytes = await pickedFile.readAsBytes();
      final filename = pickedFile.name;
      final contentType = _inferContentType(filename);

      // ── Step 2: Get presigned URL ──
      final uploadResult = await getCoverUploadUrlUseCase(
        GetCoverUploadUrlParams(filename: filename, contentType: contentType),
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

          // ── Step 3: Stream upload to presigned S3 URL with progress ──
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

          // ── Step 4: Confirm upload with API ──
          final confirmResult = await confirmCoverUploadUseCase(
            ConfirmCoverUploadParams(fileUrl: fileUrl),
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
              _uploadedCoverUrl = fileUrl;
              onUploadSuccess?.call(fileUrl);
              ToastService.showSuccess('Cover photo updated successfully');
              notifyListeners();
            },
          );
        },
      );
    } catch (e) {
      _isLoading = false;
      _uploadProgress = 0.0;
      _errorMessage = e.toString();
      ToastService.showError('Failed to upload cover photo: $e');
      notifyListeners();
    }
  }

  /// Streams [bytes] to [url] via chunked HTTP PUT, reporting progress.
  Future<void> _streamUpload({
    required String url,
    required List<int> bytes,
    required String contentType,
  }) async {
    final totalBytes = bytes.length;
    const chunkSize = 8192;

    final request = http.StreamedRequest('PUT', Uri.parse(url));
    request.headers['Content-Type'] = contentType;
    request.contentLength = totalBytes;

    final responseFuture = request.send();

    int offset = 0;
    while (offset < totalBytes) {
      final end = (offset + chunkSize).clamp(0, totalBytes);
      request.sink.add(bytes.sublist(offset, end));
      offset = end;
      _uploadProgress = offset / totalBytes;
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 16));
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
