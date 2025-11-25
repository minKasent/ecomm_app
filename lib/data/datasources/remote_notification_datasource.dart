import 'package:dio/dio.dart';
import '../../core/errors/exceptions.dart';
import '../../core/network/dio_client.dart';
import '../models/notification_model.dart';

class RemoteNotificationDataSource {
  final DioClient dioClient;

  RemoteNotificationDataSource(this.dioClient);

  Future<List<NotificationModel>> getNotifications() async {
    try {
      final response = await dioClient.get('/notifications');
      return (response.data as List)
          .map((item) => NotificationModel.fromJson(item))
          .toList();
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to fetch notifications');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<int> getUnreadCount() async {
    try {
      final response = await dioClient.get('/notifications/unread-count');
      return (response.data['count'] as num?)?.toInt() ?? 0;
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to fetch unread count');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await dioClient.post('/notifications/mark-all-read');
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to mark all as read');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await dioClient.post('/notifications/$notificationId/mark-read');
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to mark as read');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}
