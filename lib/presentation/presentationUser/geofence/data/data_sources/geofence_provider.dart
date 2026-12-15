import 'package:injectable/injectable.dart';

import '../../../../../data/models/api_response.dart';
import '../../../../../network/source/user_endpoint.dart';
import '../models/geofence_exit_report.dart';
import '../models/report_exits_result_dto.dart';
import '../models/work_boundary_dto.dart';

@Injectable()
class GeofenceAPI {
  final UserEndpoint api;

  GeofenceAPI(this.api);

  Future<ApiResponse<WorkBoundaryDto>> fetchMyWorkBoundary() async {
    return await api.fetchMyWorkBoundary();
  }

  Future<ApiResponse<ReportExitsResultDto>> reportGeofenceExits(
    List<GeofenceExitReport> reports,
  ) async {
    return await api.reportGeofenceExits(reports);
  }
}
