import 'package:http/http.dart' as http;

import '../../../../../global/core/data/base_remote_data_source.dart';

class CourseUploadRemoteDataSource extends BaseRemoteDataSource {
  CourseUploadRemoteDataSource({required http.Client client})
    : super(client: client);

  Future<Map<String, dynamic>> getUploadUrls({
    required String thumbnailFilename,
    required String thumbnailContentType,
    String? videoFilename,
    String? videoContentType,
  }) async {
    final body = <String, dynamic>{
      'thumbnailFilename': thumbnailFilename,
      'thumbnailContentType': thumbnailContentType,
    };
    if (videoFilename != null && videoContentType != null) {
      body['videoFilename'] = videoFilename;
      body['videoContentType'] = videoContentType;
    }
    final response = await post('course/assets/upload', body: body);
    final data = extractData(response);
    return data;
  }

  Future<Map<String, dynamic>> createCourse(
    Map<String, dynamic> courseData,
  ) async {
    final response = await post('course', body: courseData);
    return extractData(response);
  }
}
