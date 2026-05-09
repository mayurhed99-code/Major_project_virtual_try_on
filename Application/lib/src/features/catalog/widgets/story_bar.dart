import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/smartwear_colors.dart';
import '../../../core/theme/smartwear_typography.dart';
import '../domain/product.dart';

class StoryBar extends StatelessWidget {
  const StoryBar({super.key, required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();

    // Use products to mock stories
    final stories = products.take(8).toList();

    return SizedBox(
      height: 110,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: stories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final story = stories[index];
          // Mock some viewed state
          final isViewed = index > 3;

          return GestureDetector(
            onTap: () => context.push('/story/${story.id}'),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: isViewed
                        ? null
                        : const LinearGradient(
                            colors: [
                              SmartWearColors.secondary,
                              SmartWearColors.accent,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                    border: isViewed
                        ? Border.all(
                            color: SmartWearColors.divider,
                            width: 1.5,
                          )
                        : null,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: SmartWearColors.background,
                      shape: BoxShape.circle,
                    ),
                    child: ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: story.imageUrls.first,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: SmartWearColors.surface,
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: SmartWearColors.surface,
                          child: const Icon(Icons.error, size: 20),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  story.brand,
                  style: SmartWearTypography.body.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: SmartWearColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
