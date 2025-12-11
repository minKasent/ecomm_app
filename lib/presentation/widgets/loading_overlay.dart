import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Enum để định nghĩa các trạng thái của overlay
enum LoadingStatus { loading, success, error }

/// Widget hiển thị loading overlay với animation
class LoadingOverlay extends StatefulWidget {
  final LoadingStatus status;
  final String? message;
  final VoidCallback? onAnimationComplete;
  final Duration successDuration;
  final Color? backgroundColor;
  final Color? indicatorColor;

  const LoadingOverlay({
    super.key,
    this.status = LoadingStatus.loading,
    this.message,
    this.onAnimationComplete,
    this.successDuration = const Duration(milliseconds: 1500),
    this.backgroundColor,
    this.indicatorColor,
  });

  @override
  State<LoadingOverlay> createState() => _LoadingOverlayState();
}

class _LoadingOverlayState extends State<LoadingOverlay>
    with TickerProviderStateMixin {
  late AnimationController _loadingController;
  late AnimationController _successController;
  late Animation<double> _checkAnimation;
  late Animation<double> _circleAnimation;

  @override
  void initState() {
    super.initState();
    _loadingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    _successController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _circleAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _successController,
        curve: const Interval(0, 0.4, curve: Curves.easeOut),
      ),
    );

    _checkAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _successController,
        curve: const Interval(0.4, 1, curve: Curves.easeOut),
      ),
    );

    if (widget.status == LoadingStatus.success) {
      _playSuccessAnimation();
    }
  }

  @override
  void didUpdateWidget(LoadingOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.status == LoadingStatus.success &&
        oldWidget.status != LoadingStatus.success) {
      _playSuccessAnimation();
    }
  }

  void _playSuccessAnimation() {
    _loadingController.stop();
    _successController.forward().then((_) {
      Future.delayed(widget.successDuration, () {
        if (mounted) {
          widget.onAnimationComplete?.call();
        }
      });
    });
  }

  @override
  void dispose() {
    _loadingController.dispose();
    _successController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bgColor = widget.backgroundColor ?? Colors.black54;
    final primaryColor = widget.indicatorColor ?? theme.primaryColor;

    return Container(
      color: bgColor,
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 40),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 80,
                height: 80,
                child: _buildContent(primaryColor),
              ),
              if (widget.message != null) ...[
                const SizedBox(height: 20),
                Text(
                  widget.message!,
                  style: TextStyle(
                    color: _getMessageColor(),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.none,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _getMessageColor() {
    switch (widget.status) {
      case LoadingStatus.loading:
        return Colors.grey.shade700;
      case LoadingStatus.success:
        return const Color(0xFF4CAF50);
      case LoadingStatus.error:
        return const Color(0xFFE53935);
    }
  }

  Widget _buildContent(Color primaryColor) {
    switch (widget.status) {
      case LoadingStatus.loading:
        return _buildLoadingIndicator(primaryColor);
      case LoadingStatus.success:
        return _buildSuccessIndicator();
      case LoadingStatus.error:
        return _buildErrorIndicator();
    }
  }

  Widget _buildLoadingIndicator(Color color) {
    return AnimatedBuilder(
      animation: _loadingController,
      builder: (context, child) {
        return CustomPaint(
          size: const Size(60, 60),
          painter: _LoadingPainter(
            progress: _loadingController.value,
            color: color,
          ),
        );
      },
    );
  }

  Widget _buildSuccessIndicator() {
    return AnimatedBuilder(
      animation: _successController,
      builder: (context, child) {
        return CustomPaint(
          size: const Size(60, 60),
          painter: _SuccessPainter(
            circleProgress: _circleAnimation.value,
            checkProgress: _checkAnimation.value,
          ),
        );
      },
    );
  }

  Widget _buildErrorIndicator() {
    return const Icon(Icons.error_outline, size: 60, color: Colors.red);
  }
}

/// Painter cho loading animation
class _LoadingPainter extends CustomPainter {
  final double progress;
  final Color color;

  _LoadingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    // Background circle
    final bgPaint = Paint()
      ..color = color.withOpacity(0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    canvas.drawCircle(center, radius, bgPaint);

    // Animated arc
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    final sweepAngle = math.pi * 1.5;
    final startAngle = progress * math.pi * 2;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_LoadingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Painter cho success animation
class _SuccessPainter extends CustomPainter {
  final double circleProgress;
  final double checkProgress;

  _SuccessPainter({required this.circleProgress, required this.checkProgress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    // Draw circle
    final circlePaint = Paint()
      ..color = const Color(0xFF4CAF50)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    final sweepAngle = circleProgress * math.pi * 2;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      circlePaint,
    );

    // Fill circle when complete
    if (circleProgress >= 1) {
      final fillPaint = Paint()
        ..color = const Color(0xFF4CAF50).withOpacity(0.1)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(center, radius, fillPaint);
    }

    // Draw checkmark
    if (checkProgress > 0) {
      final checkPaint = Paint()
        ..color = const Color(0xFF4CAF50)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      final path = Path();

      // Checkmark points (relative to center)
      final startPoint = Offset(center.dx - 15, center.dy);
      final midPoint = Offset(center.dx - 5, center.dy + 12);
      final endPoint = Offset(center.dx + 18, center.dy - 10);

      path.moveTo(startPoint.dx, startPoint.dy);

      if (checkProgress <= 0.5) {
        // First part of check (going down)
        final t = checkProgress * 2;
        final currentX = startPoint.dx + (midPoint.dx - startPoint.dx) * t;
        final currentY = startPoint.dy + (midPoint.dy - startPoint.dy) * t;
        path.lineTo(currentX, currentY);
      } else {
        // Complete first part
        path.lineTo(midPoint.dx, midPoint.dy);

        // Second part of check (going up)
        final t = (checkProgress - 0.5) * 2;
        final currentX = midPoint.dx + (endPoint.dx - midPoint.dx) * t;
        final currentY = midPoint.dy + (endPoint.dy - midPoint.dy) * t;
        path.lineTo(currentX, currentY);
      }

      canvas.drawPath(path, checkPaint);
    }
  }

  @override
  bool shouldRepaint(_SuccessPainter oldDelegate) =>
      oldDelegate.circleProgress != circleProgress ||
      oldDelegate.checkProgress != checkProgress;
}
