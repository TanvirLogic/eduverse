import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../../../../global/core/services/toast_service.dart';
import '../../domain/usecases/confirm_avatar_upload_usecase.dart';
import '../../domain/usecases/get_avatar_upload_url_usecase.dart';

/// Shared provider for avatar upload across both student and mentor profiles.
///
/// Handles the complete upload flow:
/// 1. Pick image from gallery
/// 2. Get presigned URL from API
/// 3. Upload bytes to S3 via HTTP PUT
/// 4. Confirm upload with API
///
/// After a successful upload, callers should use [onUploadSuccess] callback
/// to update their cached profile with the new avatar URL.
class AvatarUploadProvider extends ChangeNotifier {
  final GetAvatarUploadUrlUseCase getAvatarUploadUrlUseCase;
  final ConfirmAvatarUploadUseCase confirmAvatarUploadUseCase;
  final ImagePicker _imagePicker;

  AvatarUploadProvider({
    required this.getAvatarUploadUrlUseCase,
    required this.confirmAvatarUploadUseCase,
    ImagePicker? imagePicker,
  }) : _imagePicker = imagePicker ?? ImagePicker();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _uploadedAvatarUrl;
  String? get uploadedAvatarUrl => _uploadedAvatarUrl;

  /// Callback invoked when the full upload+confirm flow completes successfully.
  /// Receives the new avatar URL so the caller can update its cached profile.
  void Function(String newAvatarUrl)? onUploadSuccess;

  /// Full upload flow: pick image → get presigned URL → upload to S3 → confirm.
  Future<void> uploadAvatarFromGallery() async {
    _isLoading = true;
    _errorMessage = null;
    _uploadedAvatarUrl = null;
    notifyListeners();

    try {
      // ── Step 1: Pick image from gallery ──
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (pickedFile == null) {
        _isLoading = false;
        notifyListeners();
        return; // User cancelled
      }

      final bytes = await pickedFile.readAsBytes();
      final filename = pickedFile.name;
      final contentType = _inferContentType(filename);

      // ── Step 2: Get presigned URL ──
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

          // ── Step 3: Upload bytes to presigned S3 URL ──
          final s3Response = await http.put(
            Uri.parse(uploadUrl),
            headers: {'Content-Type': contentType},
            body: bytes,
          );

          if (s3Response.statusCode != 200) {
            _isLoading = false;
            _errorMessage = 'Failed to upload image to storage';
            ToastService.showError('Failed to upload image to storage');
            notifyListeners();
            return;
          }

          // ── Step 4: Confirm upload with API ──
          final confirmResult = await confirmAvatarUploadUseCase(
            ConfirmAvatarUploadParams(fileUrl: fileUrl),
          );

          confirmResult.fold(
            (failure) {
              _isLoading = false;
              _errorMessage = failure.message;
              ToastService.showError(failure.message);
              notifyListeners();
            },
            (_) {
              _isLoading = false;
              _uploadedAvatarUrl = fileUrl;
              onUploadSuccess?.call(fileUrl);
              ToastService.showSuccess('Avatar updated successfully');
              notifyListeners();
            },
          );
        },
      );
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      ToastService.showError('Failed to upload avatar: $e');
      notifyListeners();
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
