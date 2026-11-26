import 'package:flutter/material.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/curriculum_progress_model.dart';
import 'package:lala/presentation/view_models/curriculum_view_model.dart';
import 'package:lala/presentation/widgets/curriculum/curriculum_node_widget.dart';

class CurriculumPathWidget extends StatelessWidget {
  const CurriculumPathWidget({
    super.key,
    required this.nodes,
    required this.colorKey,
    this.onNodeTap,
  });

  final List<CurriculumNodeItem> nodes;
  final String colorKey;
  final ValueChanged<CurriculumNodeItem>? onNodeTap;

  // Duolingo tarzı yumuşak S-eğrisi yatay kaydırma deseni
  static const List<double> _zigzagOffsets = [
    0.0,
    -52.0,
    -76.0,
    -48.0,
    0.0,
    52.0,
    76.0,
    48.0,
  ];

  static double _offsetForIndex(int index) {
    return _zigzagOffsets[index % _zigzagOffsets.length];
  }

  @override
  Widget build(BuildContext context) {
    if (nodes.isEmpty) return const SizedBox.shrink();

    final courseColor = AppColors.getCourseColorByKey(colorKey);
    const double itemSlotHeight = 178.0;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderColor, width: 2),
        boxShadow: const [
          BoxShadow(
            color: AppColors.borderColor,
            offset: Offset(3, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final centerX = constraints.maxWidth / 2;
          final totalHeight = nodes.length * itemSlotHeight;

          return SizedBox(
            height: totalHeight,
            width: constraints.maxWidth,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _CurriculumConnectorPainter(
                      nodes: nodes,
                      centerX: centerX,
                      slotHeight: itemSlotHeight,
                      activeColor: courseColor,
                    ),
                  ),
                ),
                for (var i = 0; i < nodes.length; i++)
                  Positioned(
                    top: i * itemSlotHeight,
                    left: 0,
                    right: 0,
                    height: itemSlotHeight,
                    child: Center(
                      child: Transform.translate(
                        offset: Offset(_offsetForIndex(i), 0),
                        child: CurriculumNodeWidget(
                          node: nodes[i],
                          colorKey: colorKey,
                          onTap: onNodeTap != null
                              ? () => onNodeTap!(nodes[i])
                              : null,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CurriculumConnectorPainter extends CustomPainter {
  _CurriculumConnectorPainter({
    required this.nodes,
    required this.centerX,
    required this.slotHeight,
    required this.activeColor,
  });

  final List<CurriculumNodeItem> nodes;
  final double centerX;
  final double slotHeight;
  final Color activeColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (nodes.length < 2) return;

    for (var i = 0; i < nodes.length - 1; i++) {
      final startX = centerX + CurriculumPathWidget._offsetForIndex(i);
      final startY = (i * slotHeight) + 64;
      final endX = centerX + CurriculumPathWidget._offsetForIndex(i + 1);
      final endY = ((i + 1) * slotHeight) + 64;

      final isCompletedSegment =
          nodes[i].status == CurriculumNodeStatus.completed;

      final path = Path()
        ..moveTo(startX, startY)
        ..cubicTo(
          startX,
          (startY + endY) / 2,
          endX,
          (startY + endY) / 2,
          endX,
          endY,
        );

      if (isCompletedSegment) {
        final paint = Paint()
          ..color = activeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8
          ..strokeCap = StrokeCap.round;
        canvas.drawPath(path, paint);
      } else {
        _drawDashedPath(
          canvas,
          path,
          Paint()
            ..color = AppColors.inactiveBorder
            ..style = PaintingStyle.stroke
            ..strokeWidth = 7
            ..strokeCap = StrokeCap.round,
        );
      }
    }
  }

  void _drawDashedPath(Canvas canvas, Path source, Paint paint) {
    const dashWidth = 10.0;
    const dashSpace = 8.0;
    for (final metric in source.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CurriculumConnectorPainter oldDelegate) {
    return oldDelegate.nodes != nodes ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.centerX != centerX;
  }
}
