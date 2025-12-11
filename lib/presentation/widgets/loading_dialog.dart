import 'package:flutter/material.dart';
import 'loading_overlay.dart';

/// Dialog helper để hiển thị loading và success animation
class LoadingDialog {
  static OverlayEntry? _overlayEntry;
  static bool _isShowing = false;

  /// Hiển thị loading dialog
  static void show(
    BuildContext context, {
    String? message,
    Color? backgroundColor,
    Color? indicatorColor,
  }) {
    if (_isShowing) return;

    _isShowing = true;
    _overlayEntry = OverlayEntry(
      builder: (context) => LoadingOverlay(
        status: LoadingStatus.loading,
        message: message ?? 'Đang xử lý...',
        backgroundColor: backgroundColor,
        indicatorColor: indicatorColor,
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  /// Ẩn loading dialog
  static void hide() {
    if (!_isShowing) return;

    _overlayEntry?.remove();
    _overlayEntry = null;
    _isShowing = false;
  }

  /// Hiển thị success animation rồi tự động ẩn
  static Future<void> showSuccess(
    BuildContext context, {
    String? message,
    Duration duration = const Duration(milliseconds: 1500),
    VoidCallback? onComplete,
  }) async {
    hide(); // Ẩn loading nếu đang hiển thị

    final completer = ValueNotifier<bool>(false);

    _isShowing = true;
    _overlayEntry = OverlayEntry(
      builder: (context) => LoadingOverlay(
        status: LoadingStatus.success,
        message: message ?? 'Thành công!',
        successDuration: duration,
        onAnimationComplete: () {
          completer.value = true;
        },
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);

    // Đợi animation hoàn thành
    await Future.doWhile(() async {
      await Future.delayed(const Duration(milliseconds: 100));
      return !completer.value;
    });

    hide();
    onComplete?.call();
  }

  /// Hiển thị error dialog
  static Future<void> showError(
    BuildContext context, {
    String? message,
    Duration duration = const Duration(milliseconds: 2000),
    VoidCallback? onComplete,
  }) async {
    hide();

    _isShowing = true;
    _overlayEntry = OverlayEntry(
      builder: (context) => LoadingOverlay(
        status: LoadingStatus.error,
        message: message ?? 'Có lỗi xảy ra!',
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);

    await Future.delayed(duration);
    hide();
    onComplete?.call();
  }

  /// Hiển thị loading, thực hiện task, rồi hiển thị kết quả
  static Future<T?> showWithResult<T>(
    BuildContext context, {
    required Future<T> Function() task,
    String? loadingMessage,
    String? successMessage,
    String? errorMessage,
    Duration successDuration = const Duration(milliseconds: 1500),
    VoidCallback? onSuccess,
    Function(dynamic error)? onError,
  }) async {
    show(context, message: loadingMessage);

    try {
      final result = await task();
      await showSuccess(
        context,
        message: successMessage,
        duration: successDuration,
        onComplete: onSuccess,
      );
      return result;
    } catch (e) {
      await showError(
        context,
        message: errorMessage ?? e.toString(),
        onComplete: () => onError?.call(e),
      );
      return null;
    }
  }
}

/// Extension để dễ sử dụng hơn với BuildContext
extension LoadingDialogExtension on BuildContext {
  /// Hiển thị loading
  void showLoading({String? message}) {
    LoadingDialog.show(this, message: message);
  }

  /// Ẩn loading
  void hideLoading() {
    LoadingDialog.hide();
  }

  /// Hiển thị success animation
  Future<void> showSuccess({
    String? message,
    Duration duration = const Duration(milliseconds: 1500),
    VoidCallback? onComplete,
  }) {
    return LoadingDialog.showSuccess(
      this,
      message: message,
      duration: duration,
      onComplete: onComplete,
    );
  }

  /// Hiển thị error
  Future<void> showErrorDialog({
    String? message,
    Duration duration = const Duration(milliseconds: 2000),
    VoidCallback? onComplete,
  }) {
    return LoadingDialog.showError(
      this,
      message: message,
      duration: duration,
      onComplete: onComplete,
    );
  }

  /// Thực hiện task với loading animation
  Future<T?> showLoadingWithResult<T>({
    required Future<T> Function() task,
    String? loadingMessage,
    String? successMessage,
    String? errorMessage,
    VoidCallback? onSuccess,
    Function(dynamic error)? onError,
  }) {
    return LoadingDialog.showWithResult<T>(
      this,
      task: task,
      loadingMessage: loadingMessage,
      successMessage: successMessage,
      errorMessage: errorMessage,
      onSuccess: onSuccess,
      onError: onError,
    );
  }
}
