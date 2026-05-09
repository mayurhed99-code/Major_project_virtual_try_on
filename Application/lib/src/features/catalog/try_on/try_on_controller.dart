import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../domain/catalog_state_models.dart';
import 'try_on_state.dart';

final tryOnControllerProvider =
    NotifierProvider.autoDispose<TryOnController, TryOnState>(
      TryOnController.new,
    );

class TryOnController extends AutoDisposeNotifier<TryOnState> {
  @override
  TryOnState build() {
    return const TryOnState();
  }

  void startAnalysis() {
    state = state.copyWith(isAnalyzing: true);
    Future<void>.delayed(const Duration(seconds: 2), () {
      if (!state.isAnalyzing) return;
      state = state.copyWith(isAnalyzing: false);
    });
  }

  void setOverlayOpacity(double value) {
    state = state.copyWith(overlayOpacity: value.clamp(0.3, 1.0));
  }

  void updateOverlayOffset(Offset delta) {
    state = state.copyWith(
      overlayOffset: state.overlayOffset + delta,
    );
  }

  void updateOverlayScale(double scale) {
    state = state.copyWith(
      overlayScale: (state.overlayScale * scale).clamp(0.5, 2.5),
    );
  }

  void setCapturedPath(String path) {
    state = state.copyWith(capturedImagePath: path);
  }

  void setCameraError(String message) {
    state = state.copyWith(cameraError: message);
  }

  void clearCameraError() {
    state = state.copyWith(clearError: true);
  }

  Future<void> recordTryOnInteraction(String productId) async {
    try {
      await ref
          .read(backendSimulatorProvider)
          .recordInteraction(
            ProductInteractionRecord(
              type: ProductInteractionType.tryOn,
              productId: productId,
              createdAt: DateTime.now().toIso8601String(),
            ),
          );
      ref.read(interactionTickProvider.notifier).state++;
    } catch (_) {
      // Non-critical — don't block the UI.
    }
  }
}
