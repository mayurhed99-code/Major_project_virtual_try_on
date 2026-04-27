import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../di/providers.dart';
import '../models/sync_status.dart';

class NetworkStatusBanner extends ConsumerWidget {
  const NetworkStatusBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnline = ref.watch(networkStatusProvider);
    final syncMap = ref.watch(syncStatusProvider);
    final pending = syncMap.values
        .where((item) => item.stage == SyncStage.queued)
        .length;

    if (isOnline && pending == 0) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final message = isOnline
        ? '$pending update${pending == 1 ? '' : 's'} waiting to sync'
        : 'Offline mode: local changes will sync when you reconnect';

    return Material(
      color: theme.colorScheme.primaryContainer,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Icon(
                isOnline ? Icons.sync_rounded : Icons.cloud_off_rounded,
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
