import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/design_constants.dart';
import '../../../core/di/providers.dart';
import '../../../core/theme/smartwear_colors.dart';
import '../../../core/widgets/async_state_view.dart';
import '../domain/product.dart';
import '../presentation/pages/product_detail_page.dart';
import 'camera_overlay_widget.dart';
import 'fitting_shimmer_widget.dart';
import 'try_on_controller.dart';

class TryOnPage extends ConsumerStatefulWidget {
  const TryOnPage({super.key, required this.productId});

  final String productId;

  @override
  ConsumerState<TryOnPage> createState() => _TryOnPageState();
}

class _TryOnPageState extends ConsumerState<TryOnPage>
    with WidgetsBindingObserver {
  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  String? _cameraErrorMessage;
  final GlobalKey _repaintKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }
    if (state == AppLifecycleState.inactive) {
      _cameraController?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() {
          _cameraErrorMessage = 'Camera not available on this device';
        });
        return;
      }

      // Prefer front camera for try-on, fallback to first available.
      final frontCameras = cameras.where(
        (c) => c.lensDirection == CameraLensDirection.front,
      );
      final selectedCamera =
          frontCameras.isNotEmpty ? frontCameras.first : cameras.first;

      _cameraController = CameraController(
        selectedCamera,
        ResolutionPreset.high,
        enableAudio: false,
      );

      await _cameraController!.initialize();

      if (!mounted) return;
      setState(() => _isCameraInitialized = true);

      // Start the "AI analysis" shimmer.
      ref.read(tryOnControllerProvider.notifier).startAnalysis();

      // Record the try-on interaction.
      ref
          .read(tryOnControllerProvider.notifier)
          .recordTryOnInteraction(widget.productId);
    } catch (error) {
      debugPrint('Camera init error: $error');
      if (mounted) {
        setState(() {
          _cameraErrorMessage = 'Could not start camera. Please try again.';
        });
      }
    }
  }

  Future<void> _captureScreenshot() async {
    try {
      final boundary = _repaintKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (byteData == null) return;

      // In a real app, save to gallery. Here we simulate the save.
      ref
          .read(tryOnControllerProvider.notifier)
          .setCapturedPath('try_on_${widget.productId}_${DateTime.now().millisecondsSinceEpoch}.png');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                const Text('Look saved to your gallery!'),
              ],
            ),
            backgroundColor: Theme.of(context).colorScheme.primary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(DesignConstants.radiusSmall),
            ),
          ),
        );
      }
    } catch (error) {
      debugPrint('Screenshot capture failed: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productProvider(widget.productId));
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.black,
      body: productAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: SmartWearColors.primary),
        ),
        error: (error, stackTrace) => AsyncStateView(
          message: 'Could not load product details for try-on.',
          icon: Icons.error_outline,
          actionLabel: 'Go Back',
          onAction: () => context.pop(),
        ),
        data: (product) => _buildTryOnBody(context, product, theme),
      ),
    );
  }

  Widget _buildTryOnBody(
    BuildContext context,
    Product product,
    ThemeData theme,
  ) {
    final tryOnState = ref.watch(tryOnControllerProvider);

    if (_cameraErrorMessage != null) {
      return _CameraErrorView(
        message: _cameraErrorMessage!,
        onDismiss: () => context.pop(),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        // Camera Preview with Overlay (inside RepaintBoundary for capture).
        RepaintBoundary(
          key: _repaintKey,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Live Camera Feed.
              if (_isCameraInitialized && _cameraController != null)
                CameraPreview(_cameraController!)
              else
                Container(color: Colors.black),

              // Product Clothing Overlay.
              CameraOverlayWidget(product: product),
            ],
          ),
        ),

        // AI Analysis Shimmer.
        if (tryOnState.isAnalyzing) const FittingShimmerWidget(),

        // Top Bar.
        _TopBar(product: product),

        // Bottom Controls.
        if (!tryOnState.isAnalyzing)
          _BottomControls(
            product: product,
            opacity: tryOnState.overlayOpacity,
            onOpacityChanged: (value) => ref
                .read(tryOnControllerProvider.notifier)
                .setOverlayOpacity(value),
            onCapture: _captureScreenshot,
            onAddToCart: () => _addToCart(product),
            onWishlistToggle: () => ref
                .read(wishlistControllerProvider.notifier)
                .toggle(product.id),
          ),
      ],
    );
  }

  Future<void> _addToCart(Product product) async {
    final size = product.sizes.isNotEmpty ? product.sizes.first : 'M';
    await ref
        .read(cartControllerProvider.notifier)
        .addProduct(product, size: size);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${product.name} added to cart')),
      );
    }
  }
}

// ---------------------------------------------------------------------------
// Top Bar
// ---------------------------------------------------------------------------
class _TopBar extends StatelessWidget {
  const _TopBar({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withValues(alpha: 0.7),
              Colors.transparent,
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignConstants.spacing8,
              vertical: DesignConstants.spacing4,
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
                const SizedBox(width: DesignConstants.spacing4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        product.brand.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white70,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                      Text(
                        product.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(
                      DesignConstants.radiusPill,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.auto_awesome,
                        color: Colors.white,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'TRY ON',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 9,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bottom Controls
// ---------------------------------------------------------------------------
class _BottomControls extends StatelessWidget {
  const _BottomControls({
    required this.product,
    required this.opacity,
    required this.onOpacityChanged,
    required this.onCapture,
    required this.onAddToCart,
    required this.onWishlistToggle,
  });

  final Product product;
  final double opacity;
  final ValueChanged<double> onOpacityChanged;
  final VoidCallback onCapture;
  final VoidCallback onAddToCart;
  final VoidCallback onWishlistToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              Colors.black.withValues(alpha: 0.85),
              Colors.transparent,
            ],
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Opacity Slider.
                Row(
                  children: [
                    Icon(
                      Icons.opacity,
                      color: Colors.white60,
                      size: 18,
                    ),
                    Expanded(
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: theme.colorScheme.primary,
                          inactiveTrackColor: Colors.white24,
                          thumbColor: Colors.white,
                          overlayColor: theme.colorScheme.primary.withValues(
                            alpha: 0.2,
                          ),
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 7,
                          ),
                          trackHeight: 3,
                        ),
                        child: Slider(
                          value: opacity,
                          min: 0.3,
                          max: 1.0,
                          onChanged: onOpacityChanged,
                        ),
                      ),
                    ),
                    Text(
                      '${(opacity * 100).toInt()}%',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.white60,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: DesignConstants.spacing16),
                // Action Buttons Row.
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _CircleAction(
                      icon: Icons.shopping_bag_outlined,
                      label: 'Cart',
                      onTap: onAddToCart,
                    ),
                    // Capture Button (large, primary).
                    GestureDetector(
                      onTap: onCapture,
                      child: Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: Center(
                          child: Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: theme.colorScheme.primary,
                              boxShadow: [
                                BoxShadow(
                                  color: theme.colorScheme.primary.withValues(
                                    alpha: 0.4,
                                  ),
                                  blurRadius: 16,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Consumer(
                      builder: (context, ref, _) {
                        final wishlistIds =
                            ref.watch(wishlistControllerProvider).valueOrNull ??
                                {};
                        final isWishlisted =
                            wishlistIds.contains(product.id);
                        return _CircleAction(
                          icon: isWishlisted
                              ? Icons.favorite
                              : Icons.favorite_border,
                          label: 'Wishlist',
                          iconColor: isWishlisted
                              ? SmartWearColors.wishlistRed
                              : null,
                          onTap: onWishlistToggle,
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Small circle action button used in bottom controls.
// ---------------------------------------------------------------------------
class _CircleAction extends StatelessWidget {
  const _CircleAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.15),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Icon(icon, color: iconColor ?? Colors.white, size: 22),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Colors.white70,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Camera error state
// ---------------------------------------------------------------------------
class _CameraErrorView extends StatelessWidget {
  const _CameraErrorView({
    required this.message,
    required this.onDismiss,
  });

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.primary.withValues(alpha: 0.15),
              ),
              child: Icon(
                Icons.videocam_off_outlined,
                size: 48,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: DesignConstants.spacing24),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: DesignConstants.spacing8),
            Text(
              'Try again later or use a device with a camera.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.white60,
              ),
            ),
            const SizedBox(height: DesignConstants.spacing24),
            FilledButton.icon(
              onPressed: onDismiss,
              icon: const Icon(Icons.arrow_back, size: 18),
              label: const Text('Go Back'),
              style: FilledButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
