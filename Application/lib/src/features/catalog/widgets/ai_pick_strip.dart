import 'package:flutter/material.dart';

import '../../../core/theme/smartwear_colors.dart';
import '../../../core/theme/smartwear_typography.dart';

class AiPickStrip extends StatefulWidget {
  const AiPickStrip({super.key, required this.onCategorySelected});

  final ValueChanged<String> onCategorySelected;

  @override
  State<AiPickStrip> createState() => _AiPickStripState();
}

class _AiPickStripState extends State<AiPickStrip> {
  int _selectedIndex = 0;

  final List<String> _categories = [
    'All',
    'Streetwear',
    'Formal',
    'Y2K',
    'Minimal',
    'Athleisure',
    'Vintage',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              const Icon(
                Icons.auto_awesome,
                color: SmartWearColors.secondary,
                size: 14,
              ),
              const SizedBox(width: 6),
              Text(
                'PICKED FOR YOU',
                style: SmartWearTypography.data.copyWith(
                  color: SmartWearColors.secondary,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final isSelected = _selectedIndex == index;
              return GestureDetector(
                onTap: () {
                  setState(() => _selectedIndex = index);
                  widget.onCategorySelected(_categories[index]);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? SmartWearColors.secondary
                        : SmartWearColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? SmartWearColors.secondary
                          : SmartWearColors.divider,
                      width: 0.5,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _categories[index],
                    style: SmartWearTypography.body.copyWith(
                      color: isSelected
                          ? SmartWearColors.primary
                          : SmartWearColors.textSecondary,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
