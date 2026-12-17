import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';

enum GaugeType { circular, linear }

class HealthGauge extends StatefulWidget {
  final double value; // 0.0 - 100.0
  final String label;
  final GaugeType type;
  final double size;
  final bool isRiskIndex; // if true, higher score is higher risk (invert colors)
  final bool animate;

  const HealthGauge({
    super.key,
    required this.value,
    this.label = 'Kesehatan Karang',
    this.type = GaugeType.circular,
    this.size = 180.0,
    this.isRiskIndex = false,
    this.animate = true,
  });

  @override
  State<HealthGauge> createState() => _HealthGaugeState();
}

class _HealthGaugeState extends State<HealthGauge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _animation = Tween<double>(begin: 0.0, end: widget.value).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    if (widget.animate) {
      _controller.forward();
    } else {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(HealthGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _animation = Tween<double>(
        begin: _animation.value,
        end: widget.value,
      ).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      );
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _getColor(double val) {
    if (widget.isRiskIndex) {
      // Risk index: 0-25 Aman, 25-50 Waspada, 50-75 Tinggi, 75-100 Kritis
      if (val >= 75) return AppColors.riskCritical;
      if (val >= 50) return AppColors.riskHigh;
      if (val >= 25) return AppColors.riskMedium;
      return AppColors.riskLow;
    } else {
      // Health score: >=75 Sehat, 50-74 Sedang, 25-49 Rusak, <25 Kritis
      final status = CoralHealthStatus.fromHealthScore(val);
      return status.color;
    }
  }

  String _getStatusText(double val) {
    if (widget.isRiskIndex) {
      final level = RiskLevel.fromRiskIndex(val.round());
      return level.label;
    } else {
      final status = CoralHealthStatus.fromHealthScore(val);
      return status.label;
    }
  }

  IconData _getStatusIcon(double val) {
    if (widget.isRiskIndex) {
      final level = RiskLevel.fromRiskIndex(val.round());
      return level.icon;
    } else {
      final status = CoralHealthStatus.fromHealthScore(val);
      return status.icon;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.type == GaugeType.linear) {
      return AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final color = _getColor(_animation.value);
          final ratio = (_animation.value / 100.0).clamp(0.0, 1.0);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
                    ),
                  ),
                  Row(
                    children: [
                      Icon(_getStatusIcon(_animation.value), size: 14, color: color),
                      const SizedBox(width: 4),
                      Text(
                        '${_animation.value.toStringAsFixed(1)}% (${_getStatusText(_animation.value)})',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  height: 10,
                  child: Stack(
                    children: [
                      Container(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.white10
                            : Colors.black.withValues(alpha: 0.08),
                      ),
                      FractionallySizedBox(
                        widthFactor: ratio,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                color.withValues(alpha: 0.8),
                                color,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      );
    }

    // Circular gauge
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final currentVal = _animation.value;
        final color = _getColor(currentVal);
        final statusText = _getStatusText(currentVal);
        final statusIcon = _getStatusIcon(currentVal);

        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(widget.size, widget.size),
                painter: _CircularGaugePainter(
                  value: currentVal / 100.0,
                  primaryColor: color,
                  trackColor: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white12
                      : Colors.black.withValues(alpha: 0.07),
                  strokeWidth: widget.size * 0.09,
                ),
              ),
              // Inside Info
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color.withValues(alpha: 0.15),
                    ),
                    child: Icon(statusIcon, color: color, size: widget.size * 0.15),
                  ),
                  // const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        currentVal.toStringAsFixed(1),
                        style: TextStyle(
                          fontSize: widget.size * 0.18,
                          fontWeight: FontWeight.w800,
                          color: Theme.of(context).colorScheme.onSurface,
                          letterSpacing: -1,
                        ),
                      ),
                      Text(
                        '%',
                        style: TextStyle(
                          fontSize: widget.size * 0.12,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    statusText,
                    style: TextStyle(
                      fontSize: widget.size * 0.08,
                      fontWeight: FontWeight.w700,
                      color: color,
                      letterSpacing: 0.5,
                    ),
                  ),
                  // const SizedBox(height: 2),
                  Text(
                    widget.label,
                    style: TextStyle(
                      fontSize: widget.size * 0.04,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CircularGaugePainter extends CustomPainter {
  final double value; // 0.0 - 1.0
  final Color primaryColor;
  final Color trackColor;
  final double strokeWidth;

  _CircularGaugePainter({
    required this.value,
    required this.primaryColor,
    required this.trackColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Track Paint
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Start from -90 degrees (top center)
    const startAngle = -math.pi / 2;
    const sweepAngle = 2 * math.pi;

    canvas.drawCircle(center, radius, trackPaint);

    // Progress Paint
    final progressPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final progressSweep = sweepAngle * value.clamp(0.0, 1.0);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      progressSweep,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CircularGaugePainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.trackColor != trackColor;
  }
}
