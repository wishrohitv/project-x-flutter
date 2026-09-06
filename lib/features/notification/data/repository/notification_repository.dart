import '../../../../core/shared/utils/match_status_code.dart';
import '../data_providers/notification_provider.dart';
import '../../../../core/shared/model/server_response_model.dart';
import '../models/domain/like_model.dart';

class NotificationRepository {
  final NotificationProvider _notificationProvider;
  NotificationRepository(this._notificationProvider);

  Future<List<dynamic>> getNotifications() async {

      final data = await _notificationProvider.getNotifications();
      checkServerResponse(ServerResponseModel.fromMap(data));
      final notices = List<Map<String, dynamic>>.from(data["data"]);
      return notices.map((notice) => buildModel(notice)).toList();

  }

  dynamic buildModel(Map<String, dynamic> notice) {
    print(notice);
    switch (notice["type"]) {
      // case "like":
      //   return LikeModel.fromMap(notice);
      // case "mention":
      //   return Mention
      default:
        return LikeModel(
          id: 4,
          notice: Notice(user: "sd", alert: "alert", post_id: 44),
          created_at: DateTime.now(),
          updated_at: DateTime.now(),
          read_at: null,
        );
    }
  }
}
