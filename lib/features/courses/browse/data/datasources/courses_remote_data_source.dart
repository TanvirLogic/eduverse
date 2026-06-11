import 'package:http/http.dart' as http;
import '../../../../../global/core/data/base_remote_data_source.dart';

class CoursesRemoteDataSource extends BaseRemoteDataSource {
  CoursesRemoteDataSource({required http.Client client}) : super(client: client);

  Future<Map<String, dynamic>> getCourseDetails(String courseId) async {
    final response = await get('courses/$courseId');
    return extractData(response);
  }

  Future<Map<String, dynamic>> getEnrolledCourse(String courseId) async {
    final response = await get('courses/$courseId/enrolled');
    return extractData(response);
  }
}
