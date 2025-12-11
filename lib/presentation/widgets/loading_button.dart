import 'package:flutter/material.dart';

/// Button với loading animation tích hợp
class LoadingButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isSuccess;
  final Color? backgroundColor;
  final Color? textColor;
  final double? width;
  final double height;
  final double borderRadius;
  final TextStyle? textStyle;
  final Duration successDuration;
  final VoidCallback? onSuccessComplete;

  const LoadingButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isSuccess = false,
    this.backgroundColor,
    this.textColor,
    this.width,
    this.height = 50,
    this.borderRadius = 12,
    this.textStyle,
    this.successDuration = const Duration(milliseconds: 1500),
    this.onSuccessComplete,
  });

  @override
  State<LoadingButton> createState() => _LoadingButtonState();
}

class _LoadingButtonState extends State<LoadingButton>
    with TickerProviderStateMixin {
  late AnimationController _loadingController;
  late AnimationController _successController;
  late AnimationController _widthController;

  late Animation<double> _checkAnimation;
  late Animation<double> _widthAnimation;

  bool _showSuccess = false;

  @override
  void initState() {
    super.initState();
    _loadingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _successController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _widthController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _checkAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _successController, curve: Curves.easeOut),
    );

    _widthAnimation = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(parent: _widthController, curve: Curves.easeInOut),
    );

    if (widget.isLoading) {
      _startLoading();
    }
  }

  @override
  void didUpdateWidget(LoadingButton oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isLoading && !oldWidget.isLoading) {
      _startLoading();
    } else if (!widget.isLoading && oldWidget.isLoading && !widget.isSuccess) {
      _stopLoading();
    }

    if (widget.isSuccess && !oldWidget.isSuccess) {
      _showSuccessAnimation();
    }
  }

  void _startLoading() {
    _widthController.forward();
    _loadingController.repeat();
  }

  void _stopLoading() {
    _loadingController.stop();
    _widthController.reverse();
  }

  void _showSuccessAnimation() {
    setState(() {
      _showSuccess = true;
    });
    _loadingController.stop();
    _successController.forward().then((_) {
      Future.delayed(widget.successDuration, () {
        if (mounted) {
          _successController.reverse();
          _widthController.reverse().then((_) {
            if (mounted) {
              setState(() {
                _showSuccess = false;
              });
              widget.onSuccessComplete?.call();
            }
          });
        }
      });
    });
  }

  @override
  void dispose() {
    _loadingController.dispose();
    _successController.dispose();
    _widthController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bgColor = widget.backgroundColor ?? theme.primaryColor;
    final txtColor = widget.textColor ?? Colors.white;

    return AnimatedBuilder(
      animation: _widthController,
      builder: (context, child) {
        final isAnimating = widget.isLoading || _showSuccess;
        final buttonWidth = widget.width ?? MediaQuery.of(context).size.width;
        final animatedWidth = isAnimating
            ? widget.height +
                  (buttonWidth - widget.height) * (1 - _widthAnimation.value)
            : buttonWidth;

        return SizedBox(
          width: animatedWidth,
          height: widget.height,
          child: ElevatedButton(
            onPressed: widget.isLoading || _showSuccess
                ? null
                : widget.onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: _showSuccess ? const Color(0xFF4CAF50) : bgColor,
              foregroundColor: txtColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  isAnimating ? widget.height / 2 : widget.borderRadius,
                ),
              ),
              padding: EdgeInsets.zero,
              elevation: 2,
            ),
            child: _buildContent(txtColor),
          ),
        );
      },
    );
  }

  Widget _buildContent(Color textColor) {
    if (_showSuccess) {
      return AnimatedBuilder(
        animation: _successController,
        builder: (context, child) {
          return CustomPaint(
            size: Size(widget.height * 0.5, widget.height * 0.5),
            painter: _CheckmarkPainter(
              progress: _checkAnimation.value,
              color: Colors.white,
            ),
          );
        },
      );
    }

    if (widget.isLoading) {
      return AnimatedBuilder(
        animation: _loadingController,
        builder: (context, child) {
          return SizedBox(
            width: widget.height * 0.5,
            height: widget.height * 0.5,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          );
        },
      );
    }

    return Text(
      widget.text,
      style:
          widget.textStyle ??
          TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
    );
  }
}

/// Painter cho checkmark animation
class _CheckmarkPainter extends CustomPainter {
  final double progress;
  final Color color;

  _CheckmarkPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();

    final startPoint = Offset(size.width * 0.15, size.height * 0.5);
    final midPoint = Offset(size.width * 0.4, size.height * 0.75);
    final endPoint = Offset(size.width * 0.85, size.height * 0.25);

    path.moveTo(startPoint.dx, startPoint.dy);

    if (progress <= 0.5) {
      final t = progress * 2;
      final currentX = startPoint.dx + (midPoint.dx - startPoint.dx) * t;
      final currentY = startPoint.dy + (midPoint.dy - startPoint.dy) * t;
      path.lineTo(currentX, currentY);
    } else {
      path.lineTo(midPoint.dx, midPoint.dy);
      final t = (progress - 0.5) * 2;
      final currentX = midPoint.dx + (endPoint.dx - midPoint.dx) * t;
      final currentY = midPoint.dy + (endPoint.dy - midPoint.dy) * t;
      path.lineTo(currentX, currentY);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CheckmarkPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
