import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../doctor_model.dart';

class DoctorApi {
  DoctorApi(this._apiClient);

  final ApiClient _apiClient;

  /// GET {baseurl2}/api/v3/establishments/users/{docexaUserMapId}/staff/rolewise
  ///
  /// Actual response shape:
  /// {
  ///   "status": "success",
  ///   "staff": {
  ///     "Therapist": [ { "id": 145, "staff_name": "...", "staff_locations": [...] } ],
  ///     "Doctor":    [ { "id": 146, "staff_name": "...", "staff_locations": [...] } ],
  ///     "doctor":    []      ← duplicate lowercase key, safe to merge
  ///   }
  /// }
  Future<List<DoctorModel>> getStaff({required int docexaUserMapId}) async {
    final response = await _apiClient.getAt(
      ApiConstants.baseurl2,
      '${ApiConstants.staffRolewise}/$docexaUserMapId/staff/rolewise',
      auth: true,
    );

    final staffNode = response['staff'];
    if (staffNode is! Map<String, dynamic>) return [];

    final result = <DoctorModel>[];
    final seenIds = <int>{};

    for (final entry in staffNode.entries) {
      final roleKey = entry.key;         // e.g. "Therapist", "Doctor", "doctor"
      final members = entry.value;
      if (members is! List) continue;

      for (final item in members) {
        if (item is! Map<String, dynamic>) continue;
        final model = DoctorModel.fromStaffJson(item, roleKey);
        // De-duplicate by id in case "Doctor"/"doctor" overlap
        if (seenIds.add(model.id)) result.add(model);
      }
    }

    return result;
  }
}
