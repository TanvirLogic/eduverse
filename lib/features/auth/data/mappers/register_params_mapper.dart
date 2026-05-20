import '../../domain/usecases/register_usecase.dart';

/// Converts a [RegisterParams] (domain layer) into the JSON map expected by
/// the registration API endpoint.
///
/// Lives in the **data** layer so that serialization logic does not leak into
/// the domain layer.
Map<String, dynamic> registerParamsToJson(RegisterParams params) {
  final data = <String, dynamic>{
    'name': params.name,
    'username': params.username,
    'email': params.email,
    'dob': params.dob,
    'password': params.password,
    'gender': params.gender,
    'role': params.role,
  };
  if (params.phone != null && params.phone!.isNotEmpty) {
    data['phone'] = params.phone;
  }
  return data;
}
