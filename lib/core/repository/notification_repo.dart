import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/list_data/list_data.dart';
import 'package:base_getx/core/models/notification/notification_model.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';

class NotificationRepository {
  static NotificationRepository get call =>
      Injection.locator<NotificationRepository>();

  Future<ListData<NotificationModel>> getListNotification(
    int partnerId, {
    String? state,
    int page = 1,
    int size = 20,
  }) async {
    const query = "{id, name, message,send_date, data,state}";
    String filter = '';
    if (state == "all") {
      filter = '[["partner_id","=",$partnerId]]';
    } else {
      filter = '[["partner_id","=",$partnerId],["state","=","$state"]]';
    }
    return ApiService.call().getNotification(query, filter, page, size);
  }

  Future<void> markNotificationViewed(int id) async {
    return ApiService.call().markNotificationViewed(
      id,
      {
        "params": {
          "data": {
            "state": "viewed",
          },
        },
      },
    );
  }
}
