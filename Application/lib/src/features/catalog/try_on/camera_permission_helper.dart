import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/design/design_constants.dart';

/// Checks camera permission and either navigates to the try-on page
/// or shows a styled bottom-sheet explaining why camera access is needed.
Future<void> requestCameraAndNavigate(
  BuildContext context,
  String productId,
) async {
  var status = await Permission.camera.status;

  if (status.isGranted) {
    if (context.mounted) context.push('/try-on/$productId');
    return;
  }

  if (status.isPermanentlyDenied) {
    if (context.mounted) {
      _showPermissionSheet(
        context,
        isPermanentlyDenied: true,
        productId: productId,
      );
    }
    return;
  }

  // First-time or previously denied — request permission.
  if (context.mounted) {
    _showPermissionSheet(
      context,
      isPermanentlyDenied: false,
      productId: productId,
    );
  }
}

void _showPermissionSheet(
  BuildContext context, {
  required bool isPermanentlyDenied,
  required String productId,
}) {
  final theme = Theme.of(context);

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(DesignConstants.radiusLarge),
      ),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outline.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: DesignConstants.spacing24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                ),
                child: Icon(
                  Icons.camera_alt_rounded,
                  size: 36,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: DesignConstants.spacing20),
              Text(
                'Camera Access Needed',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: DesignConstants.spacing8),
              Text(
                isPermanentlyDenied
                    ? 'Camera permission was permanently denied. '
                        'Please enable it in your device settings to '
                        'use the virtual try-on feature.'
                    : 'We need your camera to show a live virtual '
                        'try-on experience. Your camera feed stays '
                        'on-device and is never uploaded.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: DesignConstants.spacing24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    Navigator.pop(sheetContext);
                    if (isPermanentlyDenied) {
                      await openAppSettings();
                    } else {
                      final result = await Permission.camera.request();
                      if (result.isGranted && context.mounted) {
                        context.push('/try-on/$productId');
                      }
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        DesignConstants.buttonCornerRadius,
                      ),
                    ),
                  ),
                  child: Text(
                    isPermanentlyDenied ? 'Open Settings' : 'Allow Camera',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: DesignConstants.spacing12),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(sheetContext),
                  child: Text(
                    'Not Now',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
