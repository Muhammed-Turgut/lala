import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/curriculum_progress_model.dart';
import 'package:lala/presentation/view_models/curriculum_view_model.dart';

class CurriculumNodeWidget extends StatefulWidget {
  const CurriculumNodeWidget({
    super.key,
    required this.node,
    required this.colorKey,
    this.onTap,
  });

  final CurriculumNodeItem node;
  final String colorKey;
  final VoidCallback? onTap;

  @override
  State<CurriculumNodeWidget> createState() => _CurriculumNodeWidgetState();
}

class _CurriculumNodeWidgetState extends State<CurriculumNodeWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    if (widget.node.status == CurriculumNodeStatus.active) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant CurriculumNodeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.node.status == CurriculumNodeStatus.active &&
        !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    } else if (widget.node.status != CurriculumNodeStatus.active &&
        _pulseController.isAnimating) {
      _pulseController.stop();
      _pulseController.value = 0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final unit = widget.node.unit;
    final status = widget.node.status;
    final isCompleted = status == CurriculumNodeStatus.completed;
    final isActive = status == CurriculumNodeStatus.active;
    final isLocked = status == CurriculumNodeStatus.locked;

    final courseColor = AppColors.getCourseColorByKey(widget.colorKey);
    final courseBorder = AppColors.getCourseBorderColorByKey(widget.colorKey);

    final Color fillColor;
    final Color lipColor;
    if (isCompleted) {
      fillColor = AppColors.approveColor;
      lipColor = AppColors.approveBorderColor;
    } else if (isActive) {
      fillColor = courseColor;
      lipColor = courseBorder;
    } else {
      fillColor = AppColors.inactiveBorder;
      lipColor = AppColors.borderColor;
    }

    final double size = unit.isChestUnit ? 76 : (isActive ? 74 : 68);
    final double shadowDepth = _isPressed ? 2 : 6;

    return GestureDetector(
      onTapDown: widget.onTap != null
          ? (_) => setState(() => _isPressed = true)
          : null,
      onTapUp: widget.onTap != null
          ? (_) => setState(() => _isPressed = false)
          : null,
      onTapCancel: widget.onTap != null
          ? () => setState(() => _isPressed = false)
          : null,
      onTap: widget.onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isActive) ...[
            _ActiveCalloutBubble(color: courseColor, borderColor: courseBorder),
            const SizedBox(height: 4),
          ],
          SizedBox(
            width: size + 16,
            height: size + 14,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (isActive)
                  AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, _) {
                      final scale = 1.0 + (_pulseController.value * 0.14);
                      return Transform.scale(
                        scale: scale,
                        child: Container(
                          width: size + 14,
                          height: size + 14,
                          decoration: BoxDecoration(
                            shape: unit.isChestUnit
                                ? BoxShape.rectangle
                                : BoxShape.circle,
                            borderRadius: unit.isChestUnit
                                ? BorderRadius.circular(24)
                                : null,
                            border: Border.all(
                              color: courseColor.withAlpha(110),
                              width: 4,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 90),
                  width: size,
                  height: size,
                  margin: EdgeInsets.only(top: _isPressed ? 4 : 0),
                  decoration: BoxDecoration(
                    color: fillColor,
                    shape:
                        unit.isChestUnit ? BoxShape.rectangle : BoxShape.circle,
                    borderRadius:
                        unit.isChestUnit ? BorderRadius.circular(22) : null,
                    border: Border.all(color: lipColor, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: lipColor,
                        offset: Offset(0, shadowDepth),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Center(
                    child: _buildInnerGraphic(
                      isChest: unit.isChestUnit,
                      isCompleted: isCompleted,
                      isActive: isActive,
                      isLocked: isLocked,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isCompleted && !unit.isChestUnit) ...[
            const SizedBox(height: 2),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (index) {
                final filled = index < unit.stars;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1.5),
                  child: SvgPicture.asset(
                    filled ? AppAssets.starIcon : AppAssets.starEmptyIcon,
                    width: 15,
                    height: 15,
                  ),
                );
              }),
            ),
          ],
          const SizedBox(height: 4),
          Container(
            constraints: const BoxConstraints(maxWidth: 170),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isActive
                    ? courseBorder
                    : (isCompleted
                        ? AppColors.approveBorderColor
                        : AppColors.borderColor),
                width: isActive ? 2.5 : 1.5,
              ),
            ),
            child: Text(
              unit.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w800 : FontWeight.w700,
                fontFamily: 'Sora',
                color: isLocked ? Colors.black54 : Colors.black87,
                height: 1.15,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInnerGraphic({
    required bool isChest,
    required bool isCompleted,
    required bool isActive,
    required bool isLocked,
  }) {
    if (isChest) {
      return Opacity(
        opacity: isLocked ? 0.55 : 1.0,
        child: SvgPicture.asset(
          isCompleted ? AppAssets.chestOpenIcon : AppAssets.chestClosedIcon,
          width: 40,
          height: 40,
        ),
      );
    }

    if (isCompleted) {
      return SvgPicture.asset(
        AppAssets.okIcon,
        width: 26,
        height: 26,
        colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
      );
    }

    if (isActive) {
      return SvgPicture.asset(
        AppAssets.learnIcon,
        width: 28,
        height: 28,
        colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
      );
    }

    return SvgPicture.asset(
      AppAssets.lockIcon,
      width: 26,
      height: 26,
      colorFilter: const ColorFilter.mode(
        AppColors.borderColor,
        BlendMode.srcIn,
      ),
    );
  }
}

class _ActiveCalloutBubble extends StatelessWidget {
  const _ActiveCalloutBubble({
    required this.color,
    required this.borderColor,
  });

  final Color color;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: borderColor,
            offset: const Offset(0, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: Text(
        'ŞU AN BURADA',
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          fontFamily: 'Sora',
          color: color,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}
