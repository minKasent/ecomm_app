package com.example.ecommerce_app_backend.service;

import com.example.ecommerce_app_backend.dto.NotificationDTO;
import com.example.ecommerce_app_backend.entity.Notification;
import com.example.ecommerce_app_backend.entity.Order;
import com.example.ecommerce_app_backend.entity.OrderStatus;
import com.example.ecommerce_app_backend.entity.User;
import com.example.ecommerce_app_backend.repository.NotificationRepository;
import com.example.ecommerce_app_backend.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class NotificationService {

    private final NotificationRepository notificationRepository;
    private final UserRepository userRepository;

    /**
     * Tạo thông báo khi trạng thái đơn hàng thay đổi
     */
    @Transactional
    public void createOrderStatusNotification(Order order, OrderStatus newStatus) {
        String title;
        String message;
        String type;

        switch (newStatus) {
            case CONFIRMED:
                title = "Đơn hàng đã được xác nhận";
                message = "Đơn hàng #" + order.getId() + " của bạn đã được xác nhận và đang được chuẩn bị.";
                type = "ORDER_CONFIRMED";
                break;
            case PROCESSING:
                title = "Đơn hàng đang được xử lý";
                message = "Đơn hàng #" + order.getId() + " của bạn đang được đóng gói và chuẩn bị giao.";
                type = "ORDER_PROCESSING";
                break;
            case SHIPPED:
                title = "Đơn hàng đang được giao";
                message = "Đơn hàng #" + order.getId() + " đã được giao cho đơn vị vận chuyển. Vui lòng chú ý điện thoại!";
                type = "ORDER_SHIPPED";
                break;
            case DELIVERED:
                title = "Giao hàng thành công";
                message = "Đơn hàng #" + order.getId() + " đã được giao thành công. Cảm ơn bạn đã mua hàng!";
                type = "ORDER_DELIVERED";
                break;
            case CANCELLED:
                title = "Đơn hàng đã bị hủy";
                message = "Đơn hàng #" + order.getId() + " đã bị hủy. Nếu bạn có thắc mắc, vui lòng liên hệ với chúng tôi.";
                type = "ORDER_CANCELLED";
                break;
            default:
                return; // Không tạo notification cho PENDING
        }

        Notification notification = Notification.builder()
                .user(order.getUser())
                .title(title)
                .message(message)
                .type(type)
                .referenceId(order.getId())
                .isRead(false)
                .build();

        notificationRepository.save(notification);
    }

    /**
     * Tạo thông báo khi đặt hàng thành công
     */
    @Transactional
    public void createOrderPlacedNotification(Order order) {
        Notification notification = Notification.builder()
                .user(order.getUser())
                .title("Đặt hàng thành công")
                .message("Đơn hàng #" + order.getId() + " đã được đặt thành công. Chúng tôi sẽ xác nhận đơn hàng sớm nhất!")
                .type("ORDER_PLACED")
                .referenceId(order.getId())
                .isRead(false)
                .build();

        notificationRepository.save(notification);
    }

    /**
     * Tạo thông báo chào mừng user mới
     */
    @Transactional
    public void createWelcomeNotification(User user) {
        Notification notification = Notification.builder()
                .user(user)
                .title("Chào mừng bạn đến với GroceryMart!")
                .message("Cảm ơn bạn đã đăng ký. Khám phá ngay các sản phẩm tuyệt vời của chúng tôi!")
                .type("WELCOME")
                .referenceId(null)
                .isRead(false)
                .build();

        notificationRepository.save(notification);
    }

    /**
     * Lấy danh sách thông báo của user
     */
    @Transactional(readOnly = true)
    public List<NotificationDTO> getUserNotifications(String userEmail) {
        User user = userRepository.findByEmail(userEmail)
                .orElseThrow(() -> new RuntimeException("User not found"));

        return notificationRepository.findByUserOrderByCreatedAtDesc(user)
                .stream()
                .map(this::mapToDTO)
                .collect(Collectors.toList());
    }

    /**
     * Lấy số thông báo chưa đọc
     */
    @Transactional(readOnly = true)
    public long getUnreadCount(String userEmail) {
        User user = userRepository.findByEmail(userEmail)
                .orElseThrow(() -> new RuntimeException("User not found"));

        return notificationRepository.countByUserAndIsReadFalse(user);
    }

    /**
     * Đánh dấu tất cả thông báo là đã đọc
     */
    @Transactional
    public void markAllAsRead(String userEmail) {
        User user = userRepository.findByEmail(userEmail)
                .orElseThrow(() -> new RuntimeException("User not found"));

        notificationRepository.markAllAsReadByUser(user);
    }

    /**
     * Đánh dấu một thông báo là đã đọc
     */
    @Transactional
    public void markAsRead(String userEmail, Long notificationId) {
        User user = userRepository.findByEmail(userEmail)
                .orElseThrow(() -> new RuntimeException("User not found"));

        notificationRepository.markAsReadByIdAndUser(notificationId, user);
    }

    private NotificationDTO mapToDTO(Notification notification) {
        return NotificationDTO.builder()
                .id(notification.getId())
                .title(notification.getTitle())
                .message(notification.getMessage())
                .type(notification.getType())
                .referenceId(notification.getReferenceId())
                .isRead(notification.getIsRead())
                .createdAt(notification.getCreatedAt())
                .build();
    }
}
