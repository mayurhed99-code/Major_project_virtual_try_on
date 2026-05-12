import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/di/providers.dart';
import 'router/app_router.dart';
import '../core/theme/smartwear_theme.dart';

class FashionStoreApp extends ConsumerWidget {
  const FashionStoreApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'SmartWear',
      debugShowCheckedModeBanner: false,
      theme: SmartWearTheme.light(),
      darkTheme: SmartWearTheme.light(),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
