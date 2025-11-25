import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/notification_repository.dart';
import 'notification_event.dart';
import 'notification_state.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final NotificationRepository notificationRepository;

  NotificationBloc({required this.notificationRepository})
    : super(const NotificationInitial()) {
    on<LoadNotifications>(_onLoadNotifications);
    on<LoadUnreadCount>(_onLoadUnreadCount);
    on<MarkAllNotificationsAsRead>(_onMarkAllAsRead);
    on<MarkNotificationAsRead>(_onMarkAsRead);
  }

  Future<void> _onLoadNotifications(
    LoadNotifications event,
    Emitter<NotificationState> emit,
  ) async {
    emit(const NotificationLoading());

    final notificationsResult = await notificationRepository.getNotifications();
    final unreadCountResult = await notificationRepository.getUnreadCount();

    notificationsResult.fold(
      (failure) => emit(NotificationError(failure.message)),
      (notifications) {
        final unreadCount = unreadCountResult.fold((_) => 0, (count) => count);
        emit(
          NotificationsLoaded(
            notifications: notifications,
            unreadCount: unreadCount,
          ),
        );
      },
    );
  }

  Future<void> _onLoadUnreadCount(
    LoadUnreadCount event,
    Emitter<NotificationState> emit,
  ) async {
    final result = await notificationRepository.getUnreadCount();

    result.fold(
      (failure) => null, // Silently fail for badge update
      (count) => emit(UnreadCountLoaded(count)),
    );
  }

  Future<void> _onMarkAllAsRead(
    MarkAllNotificationsAsRead event,
    Emitter<NotificationState> emit,
  ) async {
    final result = await notificationRepository.markAllAsRead();

    result.fold((failure) => emit(NotificationError(failure.message)), (_) {
      // Reload notifications after marking all as read
      add(const LoadNotifications());
    });
  }

  Future<void> _onMarkAsRead(
    MarkNotificationAsRead event,
    Emitter<NotificationState> emit,
  ) async {
    final result = await notificationRepository.markAsRead(
      event.notificationId,
    );

    result.fold(
      (failure) => null, // Silently fail
      (_) {
        // Reload notifications after marking as read
        add(const LoadNotifications());
      },
    );
  }
}
