import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/sync_status.dart';

class SyncStatusController extends Notifier<Map<String, ResourceSyncStatus>> {
  @override
  Map<String, ResourceSyncStatus> build() => <String, ResourceSyncStatus>{};

  ResourceSyncStatus statusFor(String resource) {
    return state[resource] ?? ResourceSyncStatus(resource: resource);
  }

  void markSyncing(String resource) {
    state = {
      ...state,
      resource: statusFor(resource).copyWith(
        stage: SyncStage.syncing,
        updatedAt: DateTime.now(),
        pendingJobs: 0,
        clearMessage: true,
      ),
    };
  }

  void markQueued(String resource, String message) {
    final current = statusFor(resource);
    state = {
      ...state,
      resource: current.copyWith(
        stage: SyncStage.queued,
        updatedAt: DateTime.now(),
        message: message,
        pendingJobs: current.pendingJobs + 1,
      ),
    };
  }

  void markFailed(String resource, String message) {
    state = {
      ...state,
      resource: statusFor(resource).copyWith(
        stage: SyncStage.failed,
        updatedAt: DateTime.now(),
        message: message,
      ),
    };
  }

  void markSynced(String resource) {
    state = {
      ...state,
      resource: statusFor(resource).copyWith(
        stage: SyncStage.idle,
        updatedAt: DateTime.now(),
        pendingJobs: 0,
        clearMessage: true,
      ),
    };
  }
}
