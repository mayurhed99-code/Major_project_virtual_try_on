import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/design_constants.dart';
import '../domain/product.dart';
import 'try_on_controller.dart';

/// Draggable, pinch-to-zoom product image overlay rendered on top of the
/// camera preview. Uses [GestureDetector] + [Transform] for manipulation
/// and [ColorFiltered] for a ghost/silhouette blending effect.
class CameraOverlayWidget extends ConsumerWidget {
  const CameraOverlayWidget({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tryOnState = ref.watch(tryOnControllerProvider);
    final controller = ref.read(tryOnControllerProvider.notifier);

    if (tryOnState.isAnalyzing) {
      return const SizedBox.shrink();
    }

    return AnimatedOpacity(
      duration: DesignConstants.animationNormal,
      opacity: 1.0,
      child: GestureDetector(
        onPanUpdate: (details) {
          controller.updateOverlayOffset(details.delta);
        },
        onScaleUpdate: (details) {
          if (details.scale != 1.0) {
            controller.updateOverlayScale(details.scale > 1.0 ? 1.02 : 0.98);
          }
        },
        child: Transform.translate(
          offset: tryOnState.overlayOffset,
          child: Transform.scale(
            scale: tryOnState.overlayScale,
            child: Center(
              child: ColorFiltered(
                colorFilter: ColorFilter.mode(
                  Colors.white.withValues(alpha: tryOnState.overlayOpacity),
                  BlendMode.modulate,
                ),
                child: CachedNetworkImage(
                  imageUrl: product.imageUrls.first,
                  width: 240,
                  height: 320,
                  fit: BoxFit.contain,
                  placeholder: (context, url) => const SizedBox.shrink(),
                  errorWidget: (context, url, error) => Container(
                    width: 240,
                    height: 320,
                    decoration: BoxDecoration(
                      color: Colors.white12,
                      borderRadius: BorderRadius.circular(
                        DesignConstants.radiusMedium,
                      ),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        color: Colors.white54,
                        size: 48,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
