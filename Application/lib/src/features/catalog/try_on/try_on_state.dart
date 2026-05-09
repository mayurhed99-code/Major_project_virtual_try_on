import 'package:flutter/material.dart';

class TryOnState {
  const TryOnState({
    this.overlayOpacity = 0.7,
    this.overlayOffset = Offset.zero,
    this.overlayScale = 1.0,
    this.isAnalyzing = true,
    this.capturedImagePath,
    this.cameraError,
  });

  final double overlayOpacity;
  final Offset overlayOffset;
  final double overlayScale;
  final bool isAnalyzing;
  final String? capturedImagePath;
  final String? cameraError;

  TryOnState copyWith({
    double? overlayOpacity,
    Offset? overlayOffset,
    double? overlayScale,
    bool? isAnalyzing,
    String? capturedImagePath,
    String? cameraError,
    bool clearCapture = false,
    bool clearError = false,
  }) {
    return TryOnState(
      overlayOpacity: overlayOpacity ?? this.overlayOpacity,
      overlayOffset: overlayOffset ?? this.overlayOffset,
      overlayScale: overlayScale ?? this.overlayScale,
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
      capturedImagePath:
          clearCapture ? null : capturedImagePath ?? this.capturedImagePath,
      cameraError: clearError ? null : cameraError ?? this.cameraError,
    );
  }
}
