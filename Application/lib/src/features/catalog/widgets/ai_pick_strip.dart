import 'package:flutter/material.dart';
import '../../../core/design/design_constants.dart';
import '../../../core/theme/smartwear_colors.dart';
import '../../../core/theme/smartwear_typography.dart';

class AiPickStrip extends StatefulWidget {
  const AiPickStrip({super.key, required this.onCategorySelected});
  final ValueChanged<String> onCategorySelected;

  @override
  State<AiPickStrip> createState() => _AiPickStripState();
}

class _AiPickStripState extends State<AiPickStrip> {
  int _selected = 0;
  final _categories = const ['All', 'Women', 'Men', 'Shoes', 'Accessories', 'Workwear', 'Active'];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: DesignConstants.categoryChipHeight,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        physics: const BouncingScrollPhysics(),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final isSelected = _selected == index;
          return Padding(
            padding: EdgeInsets.only(right: index < _categories.length - 1 ? 10 : 0),
            child: GestureDetector(
              onTap: () {
                setState(() => _selected = index);
                widget.onCategorySelected(_categories[index]);
              },
              child: AnimatedContainer(
                duration: DesignConstants.animationFast,
                curve: DesignConstants.curveSmooth,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? SmartWearColors.primary : SmartWearColors.backgroundWarm,
                  borderRadius: BorderRadius.circular(DesignConstants.radiusPill),
                  border: isSelected ? null : Border.all(color: SmartWearColors.border, width: 0.5),
                ),
                child: Center(
                  child: Text(
                    _categories[index],
                    style: SmartWearTypography.label.copyWith(
                      fontSize: 13,
                      color: isSelected ? Colors.white : SmartWearColors.textBody,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
