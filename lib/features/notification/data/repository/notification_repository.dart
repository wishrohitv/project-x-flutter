import '../../../../core/shared/utils/match_status_code.dart';
import '../data_providers/notification_provider.dart';
import '../../../../core/shared/model/server_response_model.dart';
import '../models/domain/notification_model.dart';

class NotificationRepository {
  final NotificationProvider _notificationProvider;
  NotificationRepository(this._notificationProvider);

  Future<List<NotificationModel>> getNotifications() async {
    final data = await _notificationProvider.getNotifications();
    checkServerResponse(ServerResponseModel.fromMap(data));
    final notices = List<Map<String, dynamic>>.from(data["data"]);

    return notices.map((notice) => NotificationModel.fromMap(notice)).toList();
  }
}
