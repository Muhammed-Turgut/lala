import 'package:flutter/material.dart';
import 'package:lala/core/constants/app_colors.dart';

class DayItem {
  final String name;
  final String short;

  const DayItem({required this.name, required this.short});
}

class DaySelectorWidget extends StatelessWidget {
  const DaySelectorWidget({
    super.key,
    required this.selectedIndex,
    required this.onDaySelected,
    this.useShortNames = true,
    this.height = 42,
    this.padding = EdgeInsets.zero,
    this.days = defaultDays,
  });

  final int selectedIndex;
  final ValueChanged<int> onDaySelected;
  final bool useShortNames;
  final double height;
  final EdgeInsetsGeometry padding;
  final List<DayItem> days;

  static const List<DayItem> defaultDays = [
    DayItem(name: 'Pazartesi', short: 'Pzt'),
    DayItem(name: 'Salı', short: 'Sal'),
    DayItem(name: 'Çarşamba', short: 'Çar'),
    DayItem(name: 'Perşembe', short: 'Per'),
    DayItem(name: 'Cuma', short: 'Cum'),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: SizedBox(
        height: height,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: days.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final day = days[index];
            final isSelected = index == selectedIndex;
            final label = useShortNames ? day.short : day.name;

            return GestureDetector(
              onTap: () => onDaySelected(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(vertical: 2),
                padding: EdgeInsets.symmetric(
                  horizontal: useShortNames ? 16 : 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.secondaryColor : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.activeBorderColor
                        : AppColors.borderColor,
                    width: isSelected ? 3 : 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isSelected
                          ? AppColors.activeBorderColor
                          : AppColors.borderColor,
                      offset: const Offset(2, 2),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Sora',
                      color: isSelected ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
