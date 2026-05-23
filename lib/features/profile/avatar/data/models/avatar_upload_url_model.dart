/// Model representing the response from the [profile/avatar/upload-url] endpoint.
///
/// The API returns a presigned S3 URL for direct upload and the resulting
/// file URL to be sent to the confirm endpoint.
class AvatarUploadUrlModel {
  /// The presigned URL to which the image bytes are uploaded via HTTP PUT.
  final String uploadUrl;

  /// The final S3 object URL (e.g.
  /// `https://eduverse-uploads.s3.ap-south-1.amazonaws.com/avatars/abc.jpg`)
  /// that should be sent to the confirm endpoint after the upload succeeds.
  final String fileUrl;

  /// The S3 object key (e.g. `avatars/4c27aa5b-3d80-4c1e-a555-35bc806d5263.jpg`).
  /// Useful for debugging or advanced usage.
  final String? key;

  const AvatarUploadUrlModel({
    required this.uploadUrl,
    required this.fileUrl,
    this.key,
  });

  factory AvatarUploadUrlModel.fromJson(Map<String, dynamic> json) {
    return AvatarUploadUrlModel(
      uploadUrl: json['uploadUrl']?.toString() ?? '',
      fileUrl: json['fileUrl']?.toString() ?? '',
      key: json['key']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'uploadUrl': uploadUrl,
    'fileUrl': fileUrl,
    if (key != null) 'key': key,
  };
}
