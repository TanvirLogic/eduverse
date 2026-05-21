import 'package:http/http.dart' as http;

import '../../../../../global/core/data/base_remote_data_source.dart';
import '../models/avatar_upload_url_model.dart';

/// Data source for avatar upload operations.
///
/// Both student and mentor profiles use these shared endpoints.
/// Authentication (Bearer token) is handled transparently by
/// [AuthHttpClient] — no manual token logic is needed here.
class AvatarRemoteDataSource extends BaseRemoteDataSource {
  AvatarRemoteDataSource({required http.Client client}) : super(client: client);

  /// Requests a presigned S3 URL for uploading an avatar image.
  ///
  /// Returns an [AvatarUploadUrlModel] containing both the presigned
  /// [uploadUrl] (for direct S3 PUT) and the final [fileUrl] (to send
  /// to the confirm endpoint).
  Future<AvatarUploadUrlModel> getUploadUrl({
    required String filename,
    required String contentType,
  }) async {
    final response = await post(
      'profile/avatar/upload-url',
      body: {'filename': filename, 'contentType': contentType},
    );
    final data = extractData(response);
    return AvatarUploadUrlModel.fromJson(data);
  }

  /// Confirms that the avatar was uploaded to the given [fileUrl].
  ///
  /// The server updates the user's `avatarUrl` on the backend.
  Future<void> confirmUpload({required String fileUrl}) async {
    final response = await put(
      'profile/avatar/confirm',
      body: {'fileUrl': fileUrl},
    );
    extractData(response);
  }

  // ── Cover photo endpoints ──────────────────────────────────────────────

  /// Requests a presigned S3 URL for uploading a cover photo.
  Future<AvatarUploadUrlModel> getCoverUploadUrl({
    required String filename,
    required String contentType,
  }) async {
    final response = await post(
      'profile/cover/upload-url',
      body: {'filename': filename, 'contentType': contentType},
    );
    final data = extractData(response);
    return AvatarUploadUrlModel.fromJson(data);
  }

  /// Confirms that the cover photo was uploaded to the given [fileUrl].
  Future<void> confirmCoverUpload({required String fileUrl}) async {
    final response = await put(
      'profile/cover/confirm',
      body: {'fileUrl': fileUrl},
    );
    extractData(response);
  }
}
