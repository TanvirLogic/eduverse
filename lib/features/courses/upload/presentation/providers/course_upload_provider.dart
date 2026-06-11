import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../../../../global/core/services/toast_service.dart';

import '../../domain/repositories/course_upload_repository.dart';
import '../../domain/usecases/create_course_usecase.dart';
import '../../domain/usecases/get_upload_urls_usecase.dart';

class _StreamedProgressRequest extends http.BaseRequest {
  final Stream<List<int>> _stream;

  _StreamedProgressRequest(super.method, super.url, this._stream);

  @override
  http.ByteStream finalize() {
    super.finalize();
    return http.ByteStream(_stream);
  }
}

enum UploadStep {
  idle,
  uploadingUrls,
  uploadingImage,
  uploadingVideo,
  creatingCourse,
  done,
  error,
}

class CourseUploadProvider extends ChangeNotifier {
  final GetUploadUrlsUseCase getUploadUrlsUseCase;
  final CreateCourseUseCase createCourseUseCase;
  final ImagePicker _imagePicker;

  CourseUploadProvider({
    required this.getUploadUrlsUseCase,
    required this.createCourseUseCase,
    ImagePicker? imagePicker,
  }) : _imagePicker = imagePicker ?? ImagePicker();

  UploadStep _step = UploadStep.idle;
  UploadStep get step => _step;

  bool get isLoading =>
      _step != UploadStep.idle &&
      _step != UploadStep.done &&
      _step != UploadStep.error;

  double _uploadProgress = 0.0;
  double get uploadProgress => _uploadProgress;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  XFile? _thumbnailFile;
  XFile? get thumbnailFile => _thumbnailFile;

  XFile? _videoFile;
  XFile? get videoFile => _videoFile;

  String? _createdCourseId;
  String? get createdCourseId => _createdCourseId;

  bool _isCancelled = false;
  http.Client? _activeClient;

  void cancel() {
    _isCancelled = true;
    _activeClient?.close();
    _activeClient = null;
    _step = UploadStep.idle;
    _uploadProgress = 0.0;
    notifyListeners();
  }

  String get buttonText {
    switch (_step) {
      case UploadStep.uploadingUrls:
        return 'Processing...';
      case UploadStep.uploadingImage:
      case UploadStep.uploadingVideo:
        final pct = (_uploadProgress * 100).toInt();
        final base = _step == UploadStep.uploadingImage
            ? 'Uploading image'
            : 'Uploading video';
        return pct > 0 ? '$base $pct%' : base;
      case UploadStep.creatingCourse:
        return 'Creating course...';
      case UploadStep.error:
        return 'Retry';
      case UploadStep.idle:
      case UploadStep.done:
        return 'Create Course';
    }
  }

  Future<XFile?> pickThumbnail() async {
    try {
      final file = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 4096,
        maxHeight: 4096,
      );
      if (file != null) {
        _thumbnailFile = file;
        notifyListeners();
      }
      return file;
    } catch (e) {
      ToastService.showError('Failed to open gallery');
      return null;
    }
  }

  Future<XFile?> pickVideo() async {
    try {
      final file = await _imagePicker.pickVideo(source: ImageSource.gallery);
      if (file != null) {
        _videoFile = file;
        notifyListeners();
      }
      return file;
    } catch (e) {
      ToastService.showError('Failed to open gallery');
      return null;
    }
  }

  void clearThumbnail() {
    _thumbnailFile = null;
    notifyListeners();
  }

  void clearVideo() {
    _videoFile = null;
    notifyListeners();
  }

  void reset() {
    _step = UploadStep.idle;
    _errorMessage = null;
    _createdCourseId = null;
    _thumbnailFile = null;
    _videoFile = null;
    notifyListeners();
  }

  bool _checkCancelled() {
    if (_isCancelled) {
      _step = UploadStep.idle;
      _uploadProgress = 0.0;
      _errorMessage = null;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> uploadCourse({
    required String title,
    required String description,
    required String shortDescription,
    required String requirements,
    required String language,
    required String level,
    required String type,
    required double price,
  }) async {
    _isCancelled = false;
    _errorMessage = null;
    notifyListeners();

    try {
      _step = UploadStep.uploadingUrls;
      notifyListeners();

      final thumbName = _thumbnailFile!.name;
      final thumbContentType = _inferImageContentType(thumbName);

      final urlsParams = GetUploadUrlsParams(
        thumbnailFilename: thumbName,
        thumbnailContentType: thumbContentType,
        videoFilename: _videoFile?.name,
        videoContentType: _videoFile != null
            ? _inferVideoContentType(_videoFile!.name)
            : null,
      );

      final urlsResult = await getUploadUrlsUseCase(urlsParams);
      if (_checkCancelled()) return false;
      final urlsData = await urlsResult.fold((failure) async {
        _step = UploadStep.error;
        _errorMessage = failure.message;
        ToastService.showRawError(failure.message);
        notifyListeners();
        return null;
      }, (data) async => data);
      if (urlsData == null) return false;

      final innerData = urlsData['data'] as Map<String, dynamic>;
      final thumbInfo = innerData['thumbnail'] as Map<String, dynamic>;
      final thumbUploadUrl = thumbInfo['uploadUrl'] as String;
      final thumbFileUrl = thumbInfo['fileUrl'] as String;

      _step = UploadStep.uploadingImage;
      notifyListeners();

      await _uploadToS3(thumbUploadUrl, _thumbnailFile!, thumbContentType);
      if (_checkCancelled()) return false;

      String? videoFileUrl;
      final videoInfo = innerData['video'] as Map<String, dynamic>?;
      if (videoInfo != null) {
        videoFileUrl = videoInfo['fileUrl'] as String;
        final videoUploadUrl = videoInfo['uploadUrl'] as String;

        _step = UploadStep.uploadingVideo;
        notifyListeners();

        await _uploadToS3(
          videoUploadUrl,
          _videoFile!,
          _inferVideoContentType(_videoFile!.name),
        );
        if (_checkCancelled()) return false;
      }

      _step = UploadStep.creatingCourse;
      notifyListeners();

      final courseResult = await createCourseUseCase(
        CreateCourseParams(
          title: title.trim(),
          description: description.trim(),
          shortDescription: shortDescription.trim(),
          requirements: requirements.trim(),
          thumbnailUrl: thumbFileUrl,
          introVideoUrl: videoFileUrl,
          language: language,
          level: level.toUpperCase(),
          type: type.toUpperCase(),
          price: price,
        ),
      );

      return courseResult.fold(
        (failure) {
          _step = UploadStep.error;
          _errorMessage = failure.message;
          ToastService.showRawError(failure.message);
          notifyListeners();
          return false;
        },
        (data) {
          _createdCourseId = data['id']?.toString();
          _step = UploadStep.done;
          ToastService.showSuccess('Course created successfully');
          notifyListeners();
          return true;
        },
      );
    } catch (e) {
      if (_isCancelled) {
        _step = UploadStep.idle;
        _uploadProgress = 0.0;
        _errorMessage = null;
        notifyListeners();
        return false;
      }
      _step = UploadStep.error;
      _errorMessage = e.toString();
      ToastService.showRawError(_errorMessage!);
      notifyListeners();
      return false;
    }
  }

  Future<void> _uploadToS3(String url, XFile file, String contentType) async {
    _uploadProgress = 0.0;
    notifyListeners();

    final total = await file.length();
    final stream = file.openRead();

    int sent = 0;
    int lastPct = -1;

    final progressStream = stream.asyncMap((chunk) async {
      sent += chunk.length;
      final pct = sent * 100 ~/ total;
      if (pct != lastPct) {
        lastPct = pct;
        _uploadProgress = sent / total;
        notifyListeners();
        await Future<void>.delayed(const Duration(milliseconds: 16));
      }
      return chunk;
    });

    final request = _StreamedProgressRequest(
      'PUT',
      Uri.parse(url),
      progressStream,
    );
    request.headers['Content-Type'] = contentType;
    request.contentLength = total;

    final client = http.Client();
    _activeClient = client;

    try {
      final response = await client
          .send(request)
          .timeout(const Duration(hours: 6));
      _uploadProgress = 1.0;
      notifyListeners();
      if (response.statusCode != 200) {
        throw HttpException(
          'Upload failed with status ${response.statusCode}',
          uri: Uri.parse(url),
        );
      }
    } on TimeoutException {
      throw HttpException(
        'Upload timed out. Check your connection and try again.',
        uri: Uri.parse(url),
      );
    } finally {
      _uploadProgress = 0.0;
      notifyListeners();
      if (_activeClient == client) _activeClient = null;
      client.close();
    }
  }

  String _inferImageContentType(String filename) {
    final ext = filename.split('.').last.toLowerCase();
    switch (ext) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'avif':
        return 'image/avif';
      default:
        return 'image/jpeg';
    }
  }

  String _inferVideoContentType(String filename) {
    final ext = filename.split('.').last.toLowerCase();
    switch (ext) {
      case 'mp4':
        return 'video/mp4';
      case 'mov':
      case 'quicktime':
        return 'video/quicktime';
      case 'mkv':
      case 'x-matroska':
        return 'video/x-matroska';
      case 'webm':
        return 'video/webm';
      default:
        return 'video/mp4';
    }
  }
}
